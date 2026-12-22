#import "../template.typ": *

= Conclusão

O PictuRAS passou a permitir montar um vídeo do princípio ao fim: tirar os trechos que não interessam, tapar os rostos e juntar os vídeos. As três funcionalidades respeitam os limites de cada perfil, combinam com as ferramentas existentes e têm 86 testes novos; os 82 da base continuam a passar.

*O que ficou por fazer.* As matrículas exigiriam outro modelo de deteção. As transições entre vídeos e uma linha temporal com várias faixas mudariam o modelo do _pipeline_. A devolução de operações de vídeo e as réplicas do _worker_ são melhorias da base, úteis às três funcionalidades mas fora do seu âmbito.

*Lições.*

- Integrar foi sobretudo decidir o lugar de cada ferramenta. O código do corte é curto; as regras sobre ordem, quotas e combinações é que o tornam utilizável em produção.
- Uma mensagem única por trabalho evitou estados intermédios na união e simplificou as falhas.
- Um teste que verifica o objetivo (não se encontra nenhum rosto) apanhou um erro que um teste da implementação deixaria passar.
- A nível pessoal, trabalhar com IA facilitou muito e poupou muito tempo. O tempo que seria gasto a escrever código passou para os requisitos e as decisões de arquitetura.
