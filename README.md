# wiz-cloud-security

Esteira de CI com três gates do Wiz CLI. Cada etapa só começa se a anterior for aprovada.

```
call-build ───────► call-app ──────────────────────► call-deploy-dev
Scan Wiz - Build    Build Image ► Scan Wiz - App     Scan Wiz - Deploy ► Validar Deployment
```

| Gate | Workflow | O que o Wiz avalia | Política |
|---|---|---|---|
| 1. Build | `build.yml` | Imagens do `FROM` e bibliotecas do `requirements.txt` | `[SEC] - Vulnerability Management` |
| 1. Build | `build.yml` | Boas práticas do Dockerfile (CCRs) | `[SEC] - Dockerfile Security` |
| 2. App | `app.yml` | Imagem final da aplicação | `[SEC] - Vulnerability Management` |
| 3. Deploy | `deploy.yml` | Manifestos Kubernetes | `[SEC] - Kubernetes Security Posture Management` |

O orquestrador é o `cicd.yml`. Os três gates usam a action `.github/actions/wiz-scan`, que baixa e executa o Wiz CLI.

Nenhuma imagem é publicada e nada é aplicado em cluster: o último job só valida o schema do manifesto com o kubeconform.

## Configuração

1. Crie os secrets `WIZ_CLIENT_ID` e `WIZ_CLIENT_SECRET` no repositório.
2. No Wiz, as políticas precisam estar configuradas para **bloquear**. Em modo de auditoria, o CLI não falha e o gate não impede a próxima etapa.
3. Para impedir o merge, marque **todos** estes checks como obrigatórios na branch `main`. O GitHub trata um job pulado como sucesso, então exigir só o último não basta:
   - `call-build / Scan Wiz - Build`
   - `call-app / Build Image`
   - `call-app / Scan Wiz - App`
   - `call-deploy-dev / Scan Wiz - Deploy`
   - `call-deploy-dev / Validar Deployment`

## Como executar

Todo pull request roda o cenário `seguro`. Os demais são disparados em **Actions > cicd > Run workflow**:

| Cenário | Gate 1 | Gate 2 | Gate 3 |
|---|---|---|---|
| `seguro` | passa | passa | passa |
| `falha-build` | **bloqueia** | não roda | não roda |
| `falha-app` | passa | **bloqueia** | não roda |
| `falha-deploy` | passa | passa | **bloqueia** |

Os arquivos em `examples/` são vulneráveis de propósito. Não use em produção.
