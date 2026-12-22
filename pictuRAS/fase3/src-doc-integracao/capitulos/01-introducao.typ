#import "../template.typ": *

= Introdução

Este relatório descreve a integração no PictuRAS de três funcionalidades especificadas por algumas equipas da Fase 1:

- *Cortar trechos* (`remove_segments`): dividir um vídeo numa linha temporal e apagar as partes que não interessam (_split_, _split_, _delete_), como num editor de vídeo de secretária.
- *Juntar vídeos* (`join_videos`): transformar 2 a 10 vídeos do projeto num só, pela ordem escolhida.
- *Desfocar rostos* (`blur_faces`): encontrar e tapar os rostos em imagens e vídeos.

A base é o repositório oficial `picturas-um/picturas-27`, no _commit_ `0523102` (identificação completa na capa). O código da Fase 2 do meu grupo não foi utilizado. As três ferramentas funcionam no mesmo _pipeline_ e no mesmo processamento em lote das que já existiam: num só pedido é possível cortar cada vídeo, desfocar os rostos, aplicar efeitos e juntar tudo.

O texto centra-se nas diferenças face ao repositório oficial e às especificações de origem. O capítulo 2 justifica a escolha, o 3 apresenta os requisitos revistos, o 4 a arquitetura, o 5 a preparação para produção, o 6 a utilização de IA e o 7 os testes e a rastreabilidade. As instruções de execução estão no Anexo A.
