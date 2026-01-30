# 🛡️ AWS Budget Guardian

> **FinOps Automation**: Um bot Serverless que monitora custos da AWS diariamente e envia alertas no Telegram para evitar surpresas na fatura (Bill Shock).

![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazon-aws&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)

## 🏗️ Arquitetura

O projeto utiliza **Infrastructure as Code (IaC)** para provisionar uma arquitetura 100% Serverless:

1.  **Amazon EventBridge**: Atua como "Cron Job", disparando a execução todo dia às 12:00 UTC.
2.  **AWS Lambda (Python)**: Executa a lógica de negócio:
    * Consulta a API do **AWS Cost Explorer**.
    * Verifica se o gasto mensal excedeu o limite definido (Budget).
    * Monta o relatório.
3.  **Telegram API**: Recebe o alerta formatado em tempo real.

## 🚀 Tecnologias

* **Terraform**: Provisionamento de toda a infraestrutura (Roles, Policies, Function, Trigger).
* **Python 3.9**: Runtime da Lambda usando bibliotecas nativas (`boto3`, `urllib3`) para performance e leveza.
* **AWS IAM**: Gestão de permissões granulares (Princípio do Menor Privilégio).

## 🛠️ Como Deployar

### Pré-requisitos
* Conta AWS ativa.
* Terraform instalado.
* Bot no Telegram criado (via @BotFather).

### Passos

1. **Clone o repositório:**
   ```bash
   git clone [https://github.com/SEU_USUARIO/aws-budget-guardian.git](https://github.com/SEU_USUARIO/aws-budget-guardian.git)
   cd aws-budget-guardian