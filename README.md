# Todo List — Elixir + Phoenix LiveView

## Integrantes

- Hissa Bárbara Oliveira
- Yuram Almeida

**Instituição:** Universidade Federal do Maranhão (UFMA)  
**Disciplina:** Programação Funcional

## Tutorial original

[Como Criar um App Todo List com Elixir e LiveView do Zero](https://lambdageo-edu.github.io/lambdageo-tutorials/elixir/)

## Descrição

Aplicação de lista de tarefas desenvolvida de forma incremental para explorar o paradigma funcional e a arquitetura reativa do Phoenix LiveView.

A aplicação mantém seu estado no servidor e utiliza comunicação via WebSocket para atualizar a interface em tempo real. A persistência dos dados é realizada com Ecto e SQLite, utilizando schemas, migrations e changesets.

## Tecnologias utilizadas

- Elixir 1.17.2
- Erlang/OTP 26.2.2
- Phoenix 1.8.17
- Phoenix LiveView 1.1.34
- Ecto 3.15.0
- SQLite
- Tailwind CSS 4.1.7
- DaisyUI 5.0.35

## Funcionalidades

- Criação de tarefas.
- Listagem de tarefas.
- Validação de títulos obrigatórios.
- Marcação de tarefas como concluídas.
- Desmarcação de tarefas concluídas.
- Exclusão de tarefas.
- Atualização da interface em tempo real.
- Persistência dos dados no SQLite.
- Interface responsiva com suporte aos temas claro e escuro.

## Pré-requisitos

- Git.
- Elixir 1.17.2 ou versão compatível.
- Erlang/OTP 26 ou versão compatível.
- Hex e Rebar.

Node.js não é necessário para a configuração padrão.

## Como executar

### 1. Clonar o repositório

```bash
git clone https://github.com/hissa02/elixir_todo_list.git
cd elixir_todo_list
```

### 2. Preparar o ambiente

```bash
mix local.hex --force
mix local.rebar --force
```

### 3. Instalar as dependências e preparar os assets

```bash
mix setup
```

### 4. Criar e migrar o banco de dados

```bash
mix ecto.create
mix ecto.migrate
```

### 5. Iniciar o servidor

```bash
mix phx.server
```

Acesse a aplicação pelo navegador:

http://localhost:4000

## Estrutura do projeto

| Arquivo | Responsabilidade |
|---|---|
| `lib/elixir_todo_list_web/live/todo_live.ex` | Estado, eventos e renderização da interface |
| `lib/elixir_todo_list/task.ex` | Schema Task e validação com changesets |
| `lib/elixir_todo_list/repo.ex` | Comunicação com o SQLite |
| `lib/elixir_todo_list/application.ex` | Árvore de supervisão |
| `lib/elixir_todo_list_web/router.ex` | Configuração das rotas |
| `priv/repo/migrations/` | Estrutura e evolução do banco |
| `config/config.exs` | Configurações da aplicação |
| `assets/css/app.css` | Tailwind CSS e DaisyUI |
| `mix.exs` | Dependências e configuração do projeto |
| `mix.lock` | Controle das versões das dependências |

## Arquitetura

O LiveView utiliza a função `mount/3` para inicializar o estado da aplicação e carregar as tarefas armazenadas no banco.

As interações do usuário são processadas por `handle_event/3`, que executa operações de criação, atualização e exclusão através do Ecto.Repo.

Os formulários utilizam `to_form/1` e Ecto.Changeset para integração e validação dos dados.

A interface utiliza streams do Phoenix LiveView para atualizar dinamicamente os elementos da lista, sem necessidade de recarregar a página.

## Desenvolvimento incremental

O projeto foi desenvolvido seguindo as etapas do tutorial:

1. Configuração do ambiente e Git.
2. Geração do projeto Phoenix.
3. Implementação inicial do LiveView.
4. Gerenciamento de tarefas em memória.
5. Configuração do Ecto e SQLite.
6. Integração do LiveView com o banco.
7. Implementação da exclusão.
8. Implementação da conclusão de tarefas.
9. Personalização visual.
10. Documentação e finalização.

## Repositório

https://github.com/hissa02/elixir_todo_list