module "aws-dev" {
   source = "../../infrastructure"
   instancia = "t2.micro"
   regiao_aws = "us-east-1"
   chave = "IaC-Dev"
   ambiente = "Dev"
   grupoDeSeguranca = "Desenvolvimento"
   minimo = 0
   maximo = 1
   nomeGrupo = "Dev"
   producao = false
}