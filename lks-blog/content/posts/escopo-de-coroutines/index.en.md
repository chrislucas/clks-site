---
title: "Coroutine scope in three examples"
description: "Sample post: how launch, async and structured scope decide when a coroutine ends and who gets the error."
date: 2026-12-04
tags: [kotlin, coroutines]
translationKey: escopo-de-coroutines
---

> Sample post, created to validate the layout. Delete it once you write your own.

Every coroutine runs inside a scope. The scope decides how long it lives and where an exception
goes. Understanding that prevents most leaks and "vanishing" errors.

## launch: fire and forget

`launch` returns a `Job`. It carries no result, only the coroutine's lifecycle.

```kotlin {filename="Launch.kt"}
fun main() = runBlocking {
    val job = launch {
        delay(200)
        println("done")
    }
    println("fired")
    job.join()
}
```

## async: when you need the result

`async` returns a `Deferred<T>`. The result arrives with `await()`, which also rethrows the
exception, if any.

```kotlin {filename="Async.kt"}
suspend fun loadProfile(): Profile = coroutineScope {
    val user = async { api.user() }
    val posts = async { api.posts() }
    Profile(user.await(), posts.await())
}
```

### Why `coroutineScope`?

If `api.posts()` fails, `coroutineScope` cancels `api.user()` and propagates the error. Neither
call is left running on its own.

## Structured scope

The rule is simple: **a coroutine doesn't finish before its children**. On Android, that means
using `viewModelScope` or `lifecycleScope` instead of `GlobalScope`.
