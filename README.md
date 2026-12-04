# Tasks API — Trabalho Final DevOps kekw

API REST de gerenciamento de tarefas construída com **Laravel 11**, conteinerizada com **Docker** e com pipeline **CI/CD** via **GitHub Actions**. O deploy é suportado tanto em **Kubernetes** quanto em **Nomad**

## Tecnologias

| Camada | Tecnologia |
|---|---|
| Backend | Laravel 11 / PHP 8.3 |
| Banco de dados | SQLite |
| Container | Docker (Alpine) + Nginx |
| CI/CD | GitHub Actions |
| Orquestração | Kubernetes / Nomad |
| Registry | GitHub Container Registry (GHCR) |

## Endpoints da API

| Método | Rota | Descrição |
|---|---|---|
| GET | `/api/tasks` | Lista todas as tarefas |
| POST | `/api/tasks` | Cria uma nova tarefa |
| GET | `/api/tasks/{id}` | Exibe uma tarefa |
| PUT | `/api/tasks/{id}` | Atualiza uma tarefa |
| DELETE | `/api/tasks/{id}` | Remove uma tarefa |

### Exemplo de payload (POST/PUT)

```json
{
  "title": "Minha tarefa",
  "description": "Descrição opcional",
  "completed": false
}
```

## Executar localmente

### Pré-requisitos

- PHP 8.3+ com extensão `sqlite3`
- Composer 2

### Passos

```bash
# Instalar dependências
composer install

# Configurar ambiente
cp .env.example .env
php artisan key:generate

# Banco de dados
touch database/database.sqlite
php artisan migrate

# Iniciar servidor
php artisan serve
```

A API estará disponível em `http://localhost:8000`.

## Executar com Docker

```bash
docker build -t tasks-api .
docker run -p 8080:8080 tasks-api
```

A API estará disponível em `http://localhost:8080`.

## Executar testes

```bash
php artisan test
```

## Pipeline CI/CD

O pipeline está em `.github/workflows/ci-cd.yml` e possui três etapas:

1. **Testes** — executa `php artisan test` com banco SQLite em memória
2. **Build** — constrói e faz push da imagem Docker para o GHCR
3. **Deploy** — aplica os manifestos Kubernetes via `kubectl`

O deploy ocorre apenas em pushes na branch `main`. Pull requests executam apenas os testes.

### Configurar secrets no GitHub

Acesse **Settings → Secrets and variables → Actions** e adicione:

| Secret | Valor |
|---|---|
| `KUBECONFIG` | Conteúdo do kubeconfig em base64: `cat ~/.kube/config \| base64` |

> O `GITHUB_TOKEN` é gerado automaticamente pelo GitHub Actions.

## Deploy em Kubernetes

```bash
# Gerar a APP_KEY
php artisan key:generate --show

# Editar o secret com a APP_KEY gerada
# k8s/secret.yaml → campo APP_KEY

# Aplicar os manifestos
kubectl apply -f k8s/

# Verificar o deploy
kubectl get pods -n tasks-app
kubectl get svc -n tasks-app
```

## Deploy com Nomad

### Instalar Nomad

```bash
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list

sudo apt update && sudo apt install nomad
```

### Executar o job

```bash
# Iniciar agente Nomad (modo dev, apenas para testes)
sudo nomad agent -dev &

# Submeter o job
nomad job run nomad/tasks-api.nomad

# Verificar status
nomad job status tasks-api
```

## Estrutura do projeto

```
.
├── .github/workflows/ci-cd.yml   # Pipeline CI/CD
├── app/
│   ├── Http/Controllers/          # TaskController
│   └── Models/Task.php
├── database/
│   ├── factories/TaskFactory.php
│   └── migrations/
├── docker/
│   ├── nginx.conf                 # Configuração Nginx
│   └── start.sh                  # Entrypoint do container
├── k8s/
│   ├── namespace.yaml
│   ├── secret.yaml
│   ├── deployment.yaml
│   └── service.yaml
├── nomad/
│   └── tasks-api.nomad
├── routes/api.php
├── tests/Feature/TaskTest.php
└── Dockerfile
```
