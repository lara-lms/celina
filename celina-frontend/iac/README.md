 Deploy da infraestrutura

A infraestrutura para o serviço celina frontend conta com does manifestos yaml para o Kubernetes:

1. [prod-httproutes.yaml](prod-httproutes.yaml), para o ambiente de produção, ou [dev-httproutes.yaml](dev-httproutes.yaml), para o ambiente de desenvolvimento
2. [service-manifest.yaml](service-manifest.yaml)

A ordem acima não precisa ser seguida, uma vez que não são recursos dependentes.

> [!TIP]
>
> Os comandos listados aqui foram executados em no Ubuntu através do WSL, com o kubectl propriamente configurado para realizar login com o cluster.

## Realizar deploy das rotas http

Para realizar o deploy das rotas basta executar o comando abaixo para o ambiente desejado. 

Para produção:

```shell
kubectl apply -f prod-httproutes.yaml
```

Para desenvolvimento:

```shell
kubectl apply -f dev-httproutes.yaml
```
Cada manifesto possui 2 rotas, uma HTTP e outra HTTPS, com a rota HTTP configurada para redirecionar o trafego para o HTTP.

## Realizar deploy do service manifest

Para realizar o deploy do service manifest execute o comando abaixo:

```shell
NAMESPACE= API_URL= envsubst < service-manifest.yaml | kubectl apply -f -
```

- NAMESPACE: o namespace do ambiente que deseja realizar o deploy, pode ser lara-production our lara-development 
- API_URL: url da api

> [!WARNING]
>
> Atualmente a API_URL está sendo pega do arquivo [.env](../.env), devido a forma com que a imagem de homologação está funcionando. Como a imagem faz o build do projeto ao construir a imagem, as variáveis do Deployment do Kubernetes não são usados. Isso é um débito técnico, uma vez que neste caso a URL, junto com outros parâmetros não sensíveis, deva estar na pipeline de build.
