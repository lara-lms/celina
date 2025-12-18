# Deploy da infraestrutura

A infraestruture para o serviço celina backend conta com três manifestos yaml para o Kubernetes:

1. [backend-secret.yaml](backend-secret.yaml)
2. [database-secret.yaml](database-secret.yaml)
3. [service-manifest.yaml](service-manifest.yaml)
4. [prod-httproutes.yaml](prod-httproutes.yaml), para o ambiente de produção, ou [dev-httproutes.yaml](dev-httproutes.yaml), para o ambiente de desenvolvimento

Para que o deploy seja realizado com sucesso, os manifestos `backend-secret.yaml` e `database-secret.yaml` devem ser aplicados antes do `service-manifest.yaml`, já o `prod-httproutes.yaml` ou o `dev-httproutes.yaml` não precisa seguir uma ordem, uma vez que não possui dependência com os outros manifestos.

> [!TIP]
>
> Os comandos listados aqui foram executados em no Ubuntu através do WSL, com o kubectl propriamente configurado para realizar login com o cluster.

## Realizar deploy dos secrets

Para realizar o deploy do secret do backend execute o comando abaixo:

```shell
NAMESPACE= PASSWORD= envsubst < backend-secret.yaml | kubectl apply -f -
```

Em que:

- NAMESPACE: o namespace do ambiente que deseja realizar o deploy, pode ser lara-production our lara-development 
- PASSWORD: a senha do banco postgres

Para realizar o deploy do secret de banco de dados execute o comando abaixo:

```shell
NAMESPACE= DB_URL= envsubst < database-secret.yaml | kubectl apply -f -
```

Em que:

- NAMESPACE: o namespace do ambiente que deseja realizar o deploy, pode ser lara-production our lara-development
- DB_URL: a URL para conectar no banco de dados, com todos os parametros necessarios como senhar e nome de usuário. No formato: postgresql://celina-user:{senha}>@celina-postgres:5432/celina-database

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
NAMESPACE= envsubst < service-manifest.yaml | kubectl apply -f -
```

- NAMESPACE: o namespace do ambiente que deseja realizar o deploy, pode ser lara-production our lara-development
