module "aws-prod" {
   source = "../../infrastructure"
   instancia = "t2.micro"
   regiao_aws = "us-east-1"
   chave = "IaC-Prod"
   ambiente = "Prod"
   grupoDeSeguranca = "Producao"
   minimo = 1
   maximo = 10
   nomeGrupo = "Prod"
   producao = true
}