# Documentação Funcional: Worthy Me (MVP)

## 1. Visão Geral e Filosofia do Produto
O **Worthy Me** é um aplicativo focado em "descompressão cognitiva" e ancoragem pessoal. Em vez de ser um gestor de produtividade que gera culpa, o app atua como um espaço seguro e de baixíssimo atrito. Fundamentado na psicanálise (Freud/Lacan) e na neurociência (Efeito Zeigarnik), o sistema funciona de forma **passiva por padrão**. Ele serve como um espelho das intenções do usuário e como um "bloco mágico" para aliviar a sobrecarga da memória de trabalho.

## 2. Atores do Sistema
* **Usuário:** Interage com o app para descarregar tensões mentais, definir âncoras autênticas e registrar seu estado psíquico com o mínimo de esforço.
* **Sistema (O "Espelho"):** Armazena os dados localmente de forma privada, exibe reflexões filosóficas e gerencia o fluxo de anotações do "inconsciente" para o plano consciente.

## 3. Estrutura de Telas e Interações (Design Zero Atrito)

### 3.1. Tela Inicial (O Espelho Passivo)
Tela de abertura do app, sem formulários ou exigência de interação imediata.
* **Pílula Diária:** Exibe uma citação filosófica ou psicanalítica rotativa no topo da tela. Apenas para contemplação.
* **Âncoras da Semana:** Exibe de 3 a 5 cartões suaves com as prioridades do usuário. 
    * *Regra de Negócio:* Ausência total de *checkboxes*. As âncoras não podem ser riscadas para evitar a mentalidade de "dever cumprido/produtividade". Um toque no cartão apenas revela detalhes daquela âncora.
* **Termômetro da Psique:** Três botões ou ícones discretos para um check-in emocional de 1 toque:
    * 🌪️ **O Impulso (Id):** Ansiedade, fuga.
    * ⚓ **O Centro (Ego):** Equilíbrio, presença.
    * ⚖️ **O Juiz (Superego):** Culpa, auto-cobrança.
    * *Ação:* O clique não abre formulário. Apenas vira uma carta com uma micro-ação de contorno para o estado selecionado e salva o registro silenciosamente no banco.

### 3.2. O Bloco Mágico (Input Reativo)
Acesso rápido para descarregamento cognitivo, evitando o Efeito Zeigarnik.
* **Interface:** Um *Floating Action Button* (FAB) na tela inicial que levanta um *Bottom Sheet* com um único campo de texto limpo.
* **Input:** Campo de texto livre. Sem títulos, datas, categorias ou tags.
* **Ação de Soltar:** Um botão "Descarregar". Ao clicar, a nota recebe um ID e timestamp, é salva no banco de dados e desaparece da tela com uma animação suave e a mensagem: *"Guardado. Sua mente pode descansar."*

### 3.3. O Inconsciente / Baú (Input Estratégico)
Tela secundária acessada por um ícone discreto, usada para organização sob demanda (ex: planejamento semanal).
* **Interface:** Lista limpa com todas as anotações feitas no "Bloco Mágico".
* **Interação (Drag and Drop):** O usuário arrasta uma nota do Baú para transformá-la em uma das 5 "Âncoras da Semana".
* **O Filtro do Desejo:** Ao soltar a nota na área de Âncoras, o sistema exige uma validação de 1 clique: *"Isso atende a um desejo seu ou a uma expectativa do Outro?"* (Botões: Meu Desejo / Expectativa Externa). 
* **Ação:** A nota aprovada ganha o status de Âncora e é movida para a Tela Inicial. Notas rejeitadas ou inúteis podem ser excluídas com um deslize (swipe).

## 4. Requisitos Técnicos e Arquitetura (MVP)

### 4.1. Stack Recomendada
* **Front-end:** Flutter
* **Back-end** **Ruby on Rails**, **RSpec**, **Docker**, **Kubernetes**
* **Clean Architecture**
* **Design Patterns**
* **Princípios SOLID**

### 4.2. Estrutura de Dados Sugerida (Tabelas Base)
* `Notas_Bloco_Magico`: id (PK), texto (String), data_criacao (Timestamp).
* `Ancoras_Semana`: id (PK), texto (String), origem_desejo (Enum: Interno/Externo), data_promocao (Timestamp).
* `Registros_Psique`: id (PK), estado_psiquico (Enum: Id/Ego/Superego), data_registro (Timestamp).

## 5. Requisitos Não Funcionais (RNF)
* **Estética:** Interface minimalista, paleta de cores neutras e calmas, tipografia legível e espaços em branco generosos para transmitir respiro mental.