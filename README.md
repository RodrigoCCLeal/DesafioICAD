# DesafioICAD

Um teste de personalidade em formato de visual novel, que poderia servir para o início de um RPG, definindo a classe do jogador.

## Como jogar

**Requisitos:** Godot 4.7

**Executar:**
1. Abra o Godot e importe a pasta do projeto (o arquivo `project.godot`).
2. Aperte **F5**. A cena principal (`dialogo/ui/main.tscn`) já está configurada.

**Durante o jogo:**
- Digite o seu nome quando for perguntado e confirme com **Enter** ou com o botão **OK**. Ele aparece em algumas falas.
- Clique em **Continuar** para avançar as falas.
- Clique em uma das opções para responder. O nome e a cor de quem fala aparecem acima do texto.
- O botão **Histórico** (canto superior direito) mostra todas as falas e respostas da partida até aquele momento.
- Ao fim do diálogo, aparece o botão **Jogar Novamente?**.
- Depois do resultado, o jogo pergunta se você está contente e permite recomeçar, mantendo ou trocando o nome.

**O que muda o diálogo:**
- Cada resposta soma pontos para uma ou mais classes, e a classe com mais pontos é o seu resultado.
- Algumas respostas levam a perguntas diferentes (por exemplo, cidade ou fazenda).
- Algumas opções só aparecem dependendo de uma escolha ou resposta anterior.
- Depois do resultado, a conversa continua de um jeito diferente para cada classe.

**Desempate:** quando duas ou mais classes terminam com os mesmos pontos, vence a que foi favorecida pela última pergunta respondida. Se ainda houver empate, valem as perguntas listadas em `desempate` no diálogo (hoje, `q2_cont`).

## Estrutura do projeto

```
dialogo/
├── data/        Diálogos: o JSON de origem e o .tres usado pelo jogo
├── docs/        FORMATO.md, com a descrição do formato dos diálogos
├── recursos/    Classes de Resource: Dialogo, DialogoNode, DialogoOpcao,
│                DialogoResultado e Personagem
├── scripts/     Lógica: dialogue_runner.gd (o "motor" do diálogo),
│                loader_dialogo.gd (carrega e valida o JSON),
│                conversor_json.gd (converte o JSON em .tres)
└── ui/          Interface: main.tscn e main.gd
```

O `dialogue_runner.gd` não conhece a interface: ele só emite sinais, e a cena `main.tscn` reage a eles. A lógica (pontos, condições, desempate, reinício) fica toda no runner.

## Como criar um novo diálogo (sem mexer na lógica)

1. Escreva um JSON seguindo o `dialogo/docs/FORMATO.md`.
2. Ajuste os caminhos no topo de `dialogo/scripts/conversor_json.gd` e rode o script pelo editor (*Arquivo → Executar*). Ele valida o JSON e, se estiver correto, gera um arquivo `.tres`.
3. Abra `dialogo/ui/main.tscn`, selecione o nó `Main` e arraste o novo `.tres` para o campo **Dialogo** no Inspector.

Também é possível criar ou editar o `.tres` direto no Inspector do Godot.

## Declaração de uso de inteligência artificial

Foi utilizada a ferramenta de IA **Claude** (Anthropic) como assistente durante o desenvolvimento deste trabalho. O uso foi o seguinte:

**O que a IA fez:**
- Sugeriu a arquitetura (separação entre dados, lógica e interface) e organizou o desenvolvimento em passos.
- Orientou trechos de código em GDScript: o conversor de JSON para `.tres`, o `dialogue_runner.gd` e o script da interface (`main.gd`).
- Revisou os arquivos do projeto, apontou erros de sintaxe e de lógica e ajudou a diagnosticar mensagens de erro do Godot.

Todo o código sugerido pela IA foi lido, testado e adaptado pelo autor antes de entrar no projeto.
