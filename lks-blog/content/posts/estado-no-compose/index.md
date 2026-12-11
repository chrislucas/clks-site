---
title: "remember ou rememberSaveable?"
description: "Post de exemplo: o que cada um guarda, o que sobrevive à rotação de tela e quando subir o estado para o ViewModel."
date: 2026-12-09
tags: [compose, android, kotlin]
translationKey: estado-no-compose
---

> Post de exemplo, criado para validar o layout. Pode apagar quando escrever os seus.

No Compose, a função é chamada de novo a cada recomposição. Sem `remember`, qualquer variável local
volta ao valor inicial.

## remember

Guarda o valor enquanto o composable estiver na composição.

```kotlin {filename="Counter.kt"}
@Composable
fun Counter() {
    var count by remember { mutableIntStateOf(0) }
    Button(onClick = { count++ }) {
        Text("Cliques: $count")
    }
}
```

## rememberSaveable

Também sobrevive à recriação da Activity (rotação, troca de tema), porque salva o valor no
`Bundle`. Use para estado de interface que o usuário espera ver de volta, como o texto de um campo.

## Quando subir para o ViewModel

| Estado | Onde guardar |
|---|---|
| Animação, foco, scroll | `remember` |
| Texto digitado, aba selecionada | `rememberSaveable` |
| Dados da tela, carregamento, erro | `ViewModel` |
