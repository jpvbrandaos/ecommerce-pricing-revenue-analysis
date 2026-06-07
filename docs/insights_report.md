# Relatório de Insights e Recomendações
### Estratégia de Preços e Receita no E-commerce Indiano (36 meses)

**Autor:** João Pedro Brandão
**Período analisado:** Janeiro/2023 a Dezembro/2025, com 30.600 pedidos
**Fontes:** análise exploratória em Python, modelagem e consultas em PostgreSQL e dashboard executivo em Power BI

---

## 1. Resumo executivo

A receita da operação é estável, perto de R$ 2,17 bilhões somando os três anos, mas cresce pouco: 0,2% de 2023 para 2024 e 1,8% de 2024 para 2025. O achado mais importante surpreende. A profundidade do desconto quase não interfere na receita. A correlação entre o percentual de desconto e a receita é praticamente nula, e quando o desconto passa de uns 50% a receita média por pedido chega a cair. Quem puxa a receita para cima é o evento de Festival, que aumenta o ticket médio em cerca de 60% e isso vale para todas as categorias. Pelo lado geográfico a receita é bem distribuída, já que nenhum estado responde por mais de 9%, mas em produto ela se concentra, porque Premium Lifestyle e Electronics juntos somam 54%. Para o negócio a leitura é direta: existe margem indo embora em descontos que não trazem retorno, e o caminho de crescimento passa por eventos, mix de produtos e disciplina de preço, não por descontar mais.

---

## 2. Principais achados

Um achado para cada pergunta de negócio que orientou o projeto.

### Q1. Existe correlação entre desconto e receita?

Praticamente não. A correlação entre o percentual de desconto e a receita fica entre -0,03 e +0,02 em todas as categorias, ou seja, perto de zero. A relação tem formato de sino: a receita média por pedido sobe das faixas baixas até a faixa Alto (35-50%) e volta a cair na faixa Agressivo (50-65%). Descontar mais, portanto, não significa faturar mais.

### Q2. Qual o ponto ótimo de desconto por categoria?

A faixa Alto (35-50%) é a que gera a maior receita média por pedido em 7 das 8 categorias. A única exceção é Grocery Essentials, de ticket baixo e demanda mais comoditizada, cujo melhor ponto fica na faixa Médio (20-35%). Em várias categorias esse pico é mais um platô do que um pico fechado, porque a segunda melhor faixa fica bem próxima. Isso abre espaço para praticar descontos um pouco menores sem perder receita relevante, o que protege a margem.

### Q3. No Festival, os descontos agressivos se pagam?

O Festival entrega um ticket médio bem acima do período normal, com aumento de 46% a 65% conforme a categoria. Acontece que o evento também concentra os descontos mais profundos. A leitura correta é que o motor da receita é o próprio evento, com sua demanda, urgência e maior exposição, e não a profundidade do desconto. Na prática, vale investir na mecânica do evento sem partir do princípio de que foi o desconto agressivo que trouxe o resultado.

### Q4. Premium e Mass respondem diferente ao desconto?

Sim, e a diferença é grande. O Premium fatura um ticket médio maior aplicando metade do desconto do Mass, já que o desconto médio fica perto de 27% no Premium contra 42% no Mass. O segmento Mass concentra a maior parte da receita, mas é também onde se aplica o desconto mais profundo com o menor retorno por pedido. Mais uma evidência de que desconto alto não compra ticket.

### Q5. Como a concorrência influencia o desconto?

A reação à concorrência é sistêmica. Em ambiente de alta concorrência o desconto sobe em todas as combinações de categoria e marca, normalmente entre 7 e 12 pontos percentuais. O retorno dessa reação, porém, varia muito. Em algumas combinações o desconto reativo preserva ou aumenta a receita, principalmente no Premium, enquanto em outras ele destrói receita. O caso mais crítico é Premium Lifestyle com marca Mass, uma combinação importante em receita que perde faturamento por pedido justamente quando reage à concorrência.

### Q6. Quais regiões têm melhor receita ajustada pelo desconto?

A receita é bem pulverizada. O maior estado, Delhi NCR, responde por apenas 9% do total, e são necessários 11 dos 14 estados para chegar a 80% da receita. Não há dependência de poucas praças, o que reduz risco, mas também indica que o crescimento tende a ser homogêneo e não concentrado. Quando se olha eficiência, medida pela receita por ponto de desconto, Delhi NCR, Karnataka e Maharashtra aparecem na frente.

### Q7. Há sazonalidade e crescimento real?

Não há sazonalidade marcante e o crescimento real é modesto, com altas de 0,2% e 1,8% nos dois saltos anuais. A média móvel da receita mensal fica quase plana ao longo dos 36 meses. O pouco que cresce vem de uma leve expansão da base, e não de picos sazonais consistentes. Por isso as alavancas de preço e de eventos ganham ainda mais peso para mudar o patamar da receita.

### Achado complementar. A política de liquidação por estoque

Quando a pressão de estoque é alta, o desconto sobe cerca de 7 pontos percentuais, mas a receita por pedido cai 1,7% e a receita por unidade recua de forma generalizada, entre 9% e 13%. A liquidação só compensa em categorias de ticket baixo. Nas de ticket alto, como Premium Lifestyle, Electronics e Fashion, ela destrói receita. Em resumo, a empresa está pagando para girar estoque em boa parte dos casos.

---

## 3. Recomendações acionáveis

Listadas em ordem de impacto potencial.

**1. Definir um teto de desconto por categoria, com a régua em 35% a 50%.** Acima de uns 50% a receita média cai. Mover para a faixa Alto os pedidos que hoje estão na faixa Agressivo tende a manter o volume e recuperar receita por pedido, sem custo de aquisição. A faixa Agressivo deveria ficar reservada para uso tático, como queima de estoque e fim de ciclo.

**2. Realocar verba de desconto para eventos.** Como o desconto profundo não move a receita no dia a dia e o Festival move, com cerca de 60% a mais de ticket, faz mais sentido concentrar o investimento promocional na mecânica de eventos do que em descontos contínuos.

**3. Tratar o desconto reativo à concorrência caso a caso.** No lugar de uma política igual para todos, decidir por combinação de categoria e marca, interrompendo o desconto reativo onde ele destrói receita. A prioridade é Premium Lifestyle com marca Mass. Onde for preciso defender posição, usar alavancas que não sejam preço, como frete, prazo e mix.

**4. Revisar a política de liquidação por estoque.** Nas categorias de ticket alto, priorizar exposição e mix em vez de desconto, já que a liquidação corrói receita e margem por unidade. Antes de manter a política, comparar a perda de margem com o custo real de carregar estoque parado.

**5. Proteger e ampliar o mix Premium.** O segmento entrega ticket maior com menos desconto. Ganhar participação no Premium melhora a qualidade da receita.

**6. Adotar uma estratégia geográfica homogênea.** Sem concentração de receita, o crescimento precisa ser distribuído. Vale estudar o que os estados mais eficientes, como Delhi NCR e Karnataka, fazem de diferente e tentar replicar.

---

## 4. Limitações da análise

Para uma leitura honesta das conclusões.

A análise não tem dados de custo e margem, então usa a receita como métrica principal. O impacto real no lucro depende de margens que não estão na base. As recomendações de preservar receita ficam ainda mais fortes quando se pensa em margem, mas isso não foi medido aqui.

Correlação não é causa. Os padrões observados sobre desconto, Festival e concorrência são associações. Confirmar a causa exige testes controlados, como um A/B, e modelagem específica.

Os dados são observacionais, sem experimento desenhado. Fatores que não estão na base, como campanhas, sortimento e o comportamento dos concorrentes, podem influenciar os resultados.

Faltam métricas de cliente. Não há dados de custo de aquisição, recompra ou valor de vida do cliente, dimensões que completariam a avaliação da estratégia de preços.

As elasticidades são implícitas. As relações entre volume e receita por faixa de desconto foram observadas nos dados, e não estimadas com um modelo causal formal.

---

## 5. Próximos passos sugeridos

Primeiro, rodar um teste A/B na combinação Premium Lifestyle com marca Mass sob alta concorrência, trocando parte do desconto por um benefício que não seja preço e medindo o efeito na receita por pedido.

Segundo, construir um modelo de elasticidade de preço e demanda por categoria, com controle para sazonalidade e marca, para formalizar as relações observadas.

Terceiro, incorporar dados de custo e margem para transformar as recomendações de receita em impacto de lucro.

Por fim, calcular o custo de carregar estoque para decidir, com base objetiva, a política de liquidação de cada categoria.
