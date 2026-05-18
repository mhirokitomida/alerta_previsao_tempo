# Alerta de Previsao do Tempo

Projeto de estudo para uma pipeline serverless de ingestao e alerta usando Tomorrow.io e AWS.

## Entregas atuais

- Notebook local para testar a API realtime da Tomorrow.io.
- Codigo local das Lambdas Producer e Alert Consumer.
- Script local de empacotamento em zips separados.
- Infraestrutura Terraform para AWS, sem apply automatico.
- Notebooks operacionais para plan/apply/validacao e destroy/validacao.

## Arquitetura alvo

```text
EventBridge Scheduler -> Lambda Producer -> Kinesis Data Streams

Kinesis Data Streams -> Firehose -> S3 raw JSON Lines
Kinesis Data Streams -> Lambda Alert Consumer -> SNS -> email alerts
```

Detalhes: [docs/architecture.md](docs/architecture.md)

## Setup local

Crie e ative a venv:

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements-dev.txt
```

Crie os arquivos locais:

```powershell
Copy-Item .env.example .env
Copy-Item .secrets.example .secrets
```

Preencha `.env` com `AWS_PROFILE=dev`, `AWS_REGION=us-east-1` e parametros da API. Preencha `.secrets` com `TOMORROW_API_KEY` e, se for usar alertas por e-mail, `SNS_ALERT_EMAILS`.

## Operacao

Use os notebooks em ordem:

1. `notebooks/01_test_tomorrow_api.ipynb`
2. `notebooks/02_plan_apply_validate.ipynb`
3. `notebooks/03_destroy_validate.ipynb`

O apply e o destroy ficam em celulas separadas e exigem alterar explicitamente uma variavel booleana. Nao use aprovacao automatica.

## Scripts uteis

```powershell
.\scripts\package_lambdas.ps1
.\scripts\set_tomorrow_secret.ps1
.\scripts\create_sns_subscriptions.ps1
```

## Guardrails

- Nao coloque `TOMORROW_API_KEY` no Terraform.
- Nao imprima segredos em notebooks, scripts ou logs.
- Nao execute apply/destroy sem revisar o plano e a conta AWS.
- Consulte [docs/cost_checklist.md](docs/cost_checklist.md) e [docs/security_checklist.md](docs/security_checklist.md) antes de provisionar.
