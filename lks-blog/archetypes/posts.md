---
# Crie um post como page bundle: hugo new posts/<slug>/index.md
# Tradução em inglês: copie para index.en.md no mesmo diretório e mantenha o translationKey.
title: '{{ replace .File.ContentBaseName "-" " " | title }}'
description: ""
date: '{{ .Date }}'
tags: []
draft: true
translationKey: '{{ .File.ContentBaseName }}'
---
