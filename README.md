# Swift - Garuda - SQLite3

![Swift - Garuda - SQLite3](docs/swift-garuda.png)

[![natorsc - swift-garuda](https://img.shields.io/static/v1?label=natorsc&message=swift-garuda&color=blue&logo=github)](https://github.com/natorsc/swift-garuda)
[![stars - swift-garuda](https://img.shields.io/github/stars/natorsc/swift-garuda?style=social)](https://github.com/natorsc/swift-garuda)
[![forks - swift-garuda](https://img.shields.io/github/forks/natorsc/swift-garuda?style=social)](https://github.com/natorsc/swift-garuda)
[![License MIT](https://img.shields.io/static/v1?label=License&message=MIT&color=blue)](./LICENSE)

## ✨ Sobre este projeto

Um modelo inicial para a criação de aplicativos web com **Swift 6.4**, o framework **Garuda 2.2** e **SQLite3**.

> Estruturado, organizado, testável em memória e fácil de ampliar.

## 🛠 Tecnologias utilizadas

[![Swift](https://img.shields.io/badge/-swift-blue?logo=swift&logoColor=white)](https://www.swift.org)
[![Garuda](https://img.shields.io/badge/-Garuda-blue?logo=garuda&logoColor=white)](https://github.com/grepjava/garuda)

## ▶️ Como executar

### Desenvolvimento (SQLite3)

```bash
swift run
```

Por padrão, o banco SQLite é criado automaticamente em `data/app.db` (ou no caminho definido pela variável de ambiente `DATABASE_PATH`).

### Produção (Docker + PostgreSQL)

```bash
docker compose up --build
```

Quando `DATABASE_URL` está definida (como no `docker-compose.yml`), a aplicação utiliza automaticamente **PostgreSQL** via `GarudaPostgres`.

### Testes

```bash
swift test
```

## 🌐 Endpoints

* **Frontend:** `http://127.0.0.1:8000/app/`
* **Health check:** `GET /health` → `{"status":"ok","database":"up"}`
* **Listar tarefas:** `GET /tasks`
* **Buscar tarefa:** `GET /tasks/:id`
* **Criar tarefa:** `POST /tasks` — `{"title": "Minha tarefa", "done": false}` (`201 Created`)
* **Substituir tarefa:** `PUT /tasks/:id` — `{"title": "Novo título", "done": true}` (`200 OK`)
* **Atualizar parcialmente:** `PATCH /tasks/:id` — `{"done": true}` (`200 OK`)
* **Remover tarefa:** `DELETE /tasks/:id` (`204 No Content`)

## 👨‍💻 Autor

Criado com 💙 por Renato Cruz. Tem alguma dúvida ou sugestão? Entre em contato a qualquer momento!

[![Email](https://img.shields.io/badge/-Email-blueviolet?logo=gmail&logoColor=white)](mailto:natorsc@gmail.com)

O que estou ouvindo enquanto programo ou estudo 😎🎵:

[![Spotify](https://img.shields.io/badge/-Spotify-darkgreen?logo=spotify&logoColor=white)](https://open.spotify.com/playlist/1xf3u29puXlnrWO7MsaHL5)
