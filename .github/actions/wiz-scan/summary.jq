# Converte o JSON do Wiz CLI (--json-output-file) em Markdown para o Job Summary.
# Os findings sao procurados em qualquer nivel do JSON, para nao depender do layout de cada versao do CLI.

def icon: {CRITICAL:"🟣", HIGH:"🔴", MEDIUM:"🟠", LOW:"🟡", INFORMATIONAL:"🔵"}[.] // "⚪";
def rank: {CRITICAL:0, HIGH:1, MEDIUM:2, LOW:3, INFORMATIONAL:4}[.] // 5;
def sev: (.severity // "N/A") | tostring | ascii_upcase | if . == "INFO" then "INFORMATIONAL" else . end;
def badge: "\(icon) \(.)";
def html: tostring | gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;");
def cell: (. // "-") | html | gsub("[\r\n]+"; " ") | gsub("\\|"; "&#124;") | gsub("`"; "&#96;");
def code: "<code>\(cell)</code>";
def policies: [(.failedPolicyMatches // [])[] | .policy.name // empty] | unique;

# Tipos (VULNERABILITIES, SECRETS, SENSITIVE_DATA, IAC) das politicas avaliadas neste step.
# Se o JSON nao permitir identificar o tipo, devolve todos: melhor mostrar demais do que esconder findings.
def policy_types:
  ["VULNERABILITIES", "SENSITIVE_DATA", "SECRETS", "IAC"] as $known
  | ([$policy] + ($policy | split(",")) | map(gsub("^\\s+|\\s+$"; ""))) as $names
  | [(.policies? // [])[] | select(.name as $n | $names | index([$n])) | .type // empty | ascii_upcase] as $types
  | ($known | map(select(. as $t | $types | index([$t])))) as $found
  | if ($found | length) > 0 then $found else $known end;

# Caminho relativo ao repositorio, mesmo que o CLI devolva relativo ao alvo do scan
def repo_path: tostring | ltrimstr("./") | ltrimstr("/")
  | if $scan_type != "dir" or $target == "." or . == $target or startswith($target + "/") then . else "\($target)/\(.)" end;
def location($path; $line):
  if $path == null then "-"
  else ($path | repo_path) as $p
    | (if $line then ":\($line)" else "" end) as $suffix
    | if $scan_type == "dir"
      then "<a href=\"\($blob_url)/\($p | split("/") | map(@uri) | join("/"))\(if $line then "#L\($line)" else "" end)\">\($p + $suffix | cell)</a>"
      else ($path + $suffix | code) end
  end;

# Pacotes do SO nao tem caminho no JSON: vem da propria imagem, nao de um arquivo
def origin: if .file == null and .os then "Pacote do SO" else location(.file; null) end;

def counts($name; $items):
  "| \($name) | " + (["CRITICAL","HIGH","MEDIUM","LOW","INFORMATIONAL"]
    | map(. as $s | [$items[] | select(.sev == $s)] | length | if . == 0 then "-" else tostring end) | join(" | "))
  + " | **\($items | length)** |";

. as $root
| policy_types as $types
| def only($type): if $types | index([$type]) then . else [] end;
  [.. | objects | select((.rule | type) == "object" and (.matches | type) == "array")
    | . as $r | .matches[]
    | {sev: ($r | sev), rule: ($r.rule.name // $r.rule.id), file: .fileName, line: .lineNumber, found, expected,
       content: .matchContent, fix: (.remediationInstructions // $r.remediationInstructions // $r.rule.remediationInstructions),
       policies: ($r | policies)}]
  | unique | sort_by(.sev | rank) | only("IAC") | . as $iac
| $root
| [.. | objects | (.osPackages?, .libraries?, .applications?, .cpes?) | arrays | .[] | objects
    | . as $pkg | (.vulnerabilities // [])[]
    | (.vulnerability? // .) as $v
    # O caminho tambem evita que o "unique" junte o mesmo pacote encontrado em arquivos diferentes
    | {sev: ($v | sev), id: $v.name, url: $v.source, pkg: $pkg.name, version: ($pkg.version // .version),
       file: $pkg.path, os: ($pkg.detectionMethod == "PACKAGE"),
       fixed: ($v.fixedVersion // .fixedVersion), exploit: ($v.hasExploit // false), kev: ($v.hasCisaKevExploit // false)}]
  | unique | sort_by([(.sev | rank), .id]) | only("VULNERABILITIES") | . as $vulns
| $root
# So tipo e local: a descricao pode conter parte do segredo
| [.. | objects | .secrets? | arrays | .[] | objects | {sev: sev, type, file: .path, line: .lineNumber}]
  | unique | only("SECRETS") | . as $secrets
| $root
| [.. | objects | .dataFindings? | arrays | .[] | objects | {sev: sev, raw: .}] | unique | only("SENSITIVE_DATA") | . as $data
| ($iac + $vulns + $secrets + $data) as $all
| ($root.status.verdict // "-") as $verdict
| (
  "## \(if $exit_code == "0" then "✅" else "❌" end) Wiz scan: \($target | code)",
  "",
  "**\(if $exit_code == "0" then "Aprovado" elif $exit_code == "4" then "Reprovado pela política" else "Erro na execução" end)** · \($verdict | code) · exit code \($exit_code)  ",
  "**Política:** \($policy | code)  ",
  (if $root.reportUrl then "**[Ver detalhes no Wiz](<\($root.reportUrl)>)**" else empty end),
  "",
  (if ($all | length) == 0 then
    (if $exit_code == "0" then "Nenhum finding para a política avaliada. 🎉"
     else "> [!WARNING]\n> O scan falhou, mas nenhum finding da política avaliada foi encontrado no JSON. Veja o log do step." end)
  else
    "| Scanner | 🟣 Critical | 🔴 High | 🟠 Medium | 🟡 Low | 🔵 Info | Total |",
    "|---|:-:|:-:|:-:|:-:|:-:|:-:|",
    ({VULNERABILITIES: counts("🐞 Vulnerabilities"; $vulns),
      SENSITIVE_DATA: counts("📄 Sensitive Data"; $data),
      SECRETS: counts("🔑 Secrets"; $secrets),
      IAC: counts("⚙️ IaC Misconfigurations"; $iac)}[$types[]]),
    (if ($types | length) > 1 then counts("**Total**"; $all) else empty end)
  end),
  "",
  (if ($iac | length) > 0 then
    "### ⚙️ IaC Misconfigurations", "",
    # Visao por arquivo: conta todos os findings, inclusive os que passam do limite das tabelas abaixo
    "#### Arquivos impactados", "",
    "| Arquivo | 🟣 Critical | 🔴 High | 🟠 Medium | 🟡 Low | 🔵 Info | Total |",
    "|---|:-:|:-:|:-:|:-:|:-:|:-:|",
    ($iac | group_by(.file) | sort_by([(map(.sev | rank) | min), -length])[] | counts(location(.[0].file; null); .)),
    "", "#### Findings", "",
    "| Severidade | Regra | Local | Trecho |", "|---|---|---|---|",
    ($iac[:$limit][] | "| \(.sev | badge) | \(.rule | cell) | \(location(.file; .line)) | \(.content | code) |"),
    "", "#### Como corrigir", "",
    ($iac[:$limit][] |
      "<details><summary>\(.sev | icon) <b>\(.rule | cell)</b> em \(.file // "-" | cell)\(if .line then ":\(.line)" else "" end)</summary>", "",
      (if .fix then "- **Correção:** \(.fix | cell)" else empty end),
      "- **Encontrado:** \(.found | code)",
      "- **Esperado:** \(.expected | code)",
      (if (.policies | length) > 0 then "- **Política violada:** \(.policies | map(code) | join(", "))" else empty end),
      "", "</details>", "")
  else empty end),
  (if ($vulns | length) > 0 then
    "### 🐞 Vulnerabilities", "",
    "| Severidade | CVE | Pacote | Versão | Corrigido em | Origem | Exploit |", "|---|---|---|---|---|---|---|",
    ($vulns[:$limit][] | "| \(.sev | badge) | \(if .url then "<a href=\"\(.url | html)\">\(.id | cell)</a>" else (.id | cell) end) | \(.pkg | code) | \(.version | cell) | \(.fixed | cell) | \(origin) | \(if .kev then "🔥 CISA KEV" elif .exploit then "⚠️ Sim" else "-" end) |"),
    ""
  else empty end),
  (if ($secrets | length) > 0 then
    "### 🔑 Secrets", "", "| Tipo | Local |", "|---|---|",
    ($secrets[:$limit][] | "| \(.type | cell) | \(location(.file; .line)) |"), ""
  else empty end),
  (if ([$iac, $vulns, $secrets] | map(length) | max) > $limit then
    "> [!NOTE]\n> Cada tabela mostra no máximo \($limit) itens. A lista completa está no Wiz.", "" else empty end)
)
