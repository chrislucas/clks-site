---
title: "Escopo de coroutines em três exemplos"
description: "Post de exemplo: como launch, async e o escopo estruturado decidem quando uma coroutine termina e quem recebe o erro."
date: 2026-12-04
tags: [kotlin, coroutines]
translationKey: escopo-de-coroutines
---

> Post de exemplo, criado para validar o layout. Pode apagar quando escrever os seus.

Toda coroutine roda dentro de um escopo. O escopo define até quando ela vive e para onde vai uma
exceção. Entender isso evita a maior parte dos vazamentos e dos erros "sumidos".

## launch: dispara e esquece

`launch` devolve um `Job`. Ele não carrega resultado, só o ciclo de vida da coroutine.

```kotlin {filename="Launch.kt"}
fun main() = runBlocking {
    val job = launch {
        delay(200)
        println("terminei")
    }
    println("disparei")
    job.join()
}
```

## async: quando você precisa do resultado

`async` devolve um `Deferred<T>`. O resultado chega com `await()`, que também relança a exceção,
se houver.

```kotlin {filename="Async.kt"}
suspend fun loadProfile(): Profile = coroutineScope {
    val user = async { api.user() }
    val posts = async { api.posts() }
    Profile(user.await(), posts.await())
}
```

### Por que `coroutineScope`?

Se `api.posts()` falhar, `coroutineScope` cancela `api.user()` e propaga o erro. Nenhuma das duas
fica rodando sozinha.

## Escopo estruturado

A regra é simples: **uma coroutine não termina antes das filhas**. No Android, isso quer dizer usar
`viewModelScope` ou `lifecycleScope` em vez de `GlobalScope`.
