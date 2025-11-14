# 🚚 App de Gerenciamento de Entregas (Multi-Role)

## 🌟 Visão Geral do Projeto

Este projeto é um aplicativo **Flutter** construído para simular um sistema de gerenciamento de entregas com **múltiplos perfis de usuário (Multi-Role)**.

O principal objetivo foi demonstrar a implementação de um sistema de autorização robusto (*Role-Based Access Control - RBAC*), onde diferentes usuários (Cliente, Entregador, e Gestores) têm **fluxos e permissões de acesso totalmente segregados** dentro do mesmo código-fonte.

**Tecnologias Foco:** Flutter (Dart), Provider (Gerenciamento de Estado), Firebase Auth & Firestore (para regras de segurança e persistência de dados).

***

## 🔑 Acessos e Perfis de Teste

Utilize as seguintes credenciais para testar os diferentes fluxos de navegação e permissões:

| Perfil | Email de Teste | Senha | Permissões Chave |
| :--- | :--- | :--- | :--- |
| **Gestor/Admin** | `gestor@teste.com` | `senha123` | Controle Total: Criação de entregas e Gerenciamento de Usuários. |
| **Entregador** | `entrega@teste.com` | `senha123` | Visualiza apenas entregas atribuídas; Altera o status (`Pendente` -> `Concluída`). |
| **Cliente** | `cliente@teste.com` | `senha123` | Visualiza apenas suas próprias entregas (solicitadas). |

***

## 🚀 Estrutura de Funcionalidades (RBAC)

O projeto implementa uma segregação de acesso e funcionalidades baseada na *role* do usuário:

### 👤 Sistema de Usuários e Segurança

* **Controle de Roles:** Criação de usuários com **roles específicas** (`cliente`, `entregador`, `admin`, `master`) que definem o fluxo de navegação após o login.
* **Gerenciamento (Admin/Gestor):** Usuários com a *role* `Admin` ou `Master` têm acesso a telas de gerenciamento completo de usuários (criação, listagem e exclusão).
* **Regras de Segurança:** O acesso aos dados é controlado no **Firestore** com *rules* implementadas para garantir a proteção (ex: um `cliente` só pode ler os documentos com o seu próprio `uid`).

### 📦 Gerenciamento de Entregas

* **Criação de Entregas (Admin/Master):** Formulário completo com validação de dados:
    * Seleção obrigatória de **Cliente** e **Entregador** (vinculando a entrega aos seus respectivos IDs).
    * Recurso de **Criação Rápida** de novos Clientes/Entregadores diretamente do formulário.
    * Geração de **numeração sequencial automática** para rastreio.
* **Controle de Status (Entregador):** Entregadores são os únicos que podem atualizar o status da entrega entre **"Pendente"** e **"Concluída"**.

### 📊 Visualização e Consistência

* **Visualização Segregada:** A listagem de entregas é filtrada automaticamente com base na *role* do usuário logado.
* **Interface Consistente:** Todas as telas utilizam o **Menu Hamburger** no canto superior esquerdo, mas as **opções de navegação são dinâmicas**, exibindo apenas os links permitidos pela *role* do usuário.
* **Contatos (Não Concluído):** A tela de criação e exclusão de contatos externos não foi finalizada.

***

## 🛠️ Configuração Local (Firebase Emulator)

Para testar o projeto localmente com as regras de segurança e *roles* sem custos, o uso do Firebase Emulator Suite é o método recomendado.

### Pré-requisitos:

-   Flutter SDK
-   Node.js + npm
-   Firebase CLI (`npm install -g firebase-tools`)

### Inicialização (uma vez por projeto):

```powershell
firebase init emulators