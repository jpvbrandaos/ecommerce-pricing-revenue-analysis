# Análise de Estratégia de Preços e Receita no E-commerce

Análise de ponta a ponta sobre 3 anos de vendas de um e-commerce indiano (30.600 pedidos, de janeiro de 2023 a dezembro de 2025). O projeto investiga uma pergunta de negócio só: a estratégia de descontos da empresa está gerando receita real ou apenas trocando margem por volume? A resposta vira recomendações de preço acionáveis, sustentadas por análise em Python, modelagem em SQL e um dashboard executivo em Power BI.

![Capa do dashboard](powerbi/dashboard_pagina1.png)

---

## O problema de negócio

A empresa cresceu em volume de pedidos, principalmente em períodos promocionais e festivais, mas a receita por pedido não acompanhou esse avanço na mesma proporção. A liderança comercial levantou a dúvida central deste projeto:

> "Nossa estratégia de descontos está gerando receita real ou estamos apenas trocando rentabilidade por volume?"

A base não tem dados de custo nem de margem, então a análise usa a receita e seus derivados (receita por pedido, receita por unidade e receita ajustada pelo desconto) como aproximações para avaliar a eficiência da estratégia promocional.

## Perguntas de negócio

| Nº | Pergunta | Onde é respondida |
|---:|----------|-------------------|
| 1 | Existe correlação entre o percentual de desconto e a receita gerada? | Python, SQL |
| 2 | Qual o ponto ótimo de desconto por categoria de produto? | Python, SQL |
| 3 | Durante os festivais, os descontos agressivos se pagam em receita? | Python, SQL, BI |
| 4 | Premium e Mass respondem de formas diferentes ao desconto? | Python, SQL |
| 5 | Como a intensidade de concorrência influencia o desconto praticado? | Python |
| 6 | Quais regiões têm melhor receita ajustada pelo desconto? | SQL, BI |
| 7 | Existe sazonalidade na receita ao longo dos 3 anos? Houve crescimento real? | Python, BI |

## Principais achados

A profundidade do desconto quase não interfere na receita. A correlação entre desconto e receita fica perto de zero em todas as categorias, e quando o desconto passa de uns 50% a receita média por pedido até cai. Quem puxa a receita para cima é o evento de Festival, que eleva o ticket médio em torno de 60% em todas as categorias.

A receita é bem distribuída entre estados (nenhum passa de 9%, e são precisos 11 dos 14 para somar 80%), mas concentrada em produto, já que Premium Lifestyle e Electronics somam 54% do total. O crescimento real é modesto: 0,2% de 2023 para 2024 e 1,8% de 2024 para 2025.

A leitura para o negócio é direta. Existe margem indo embora em descontos que não trazem retorno, e o caminho de crescimento passa por eventos, mix de produtos e disciplina de preço, não por descontar mais.

![Trade-off entre volume e receita por faixa de desconto](images/15_tradeoff_volume_receita_desconto_refinado.png)

O relatório completo, com um achado por pergunta de negócio, recomendações e limitações, está em [`docs/insights_report.md`](docs/insights_report.md).

## Dashboard

O dashboard tem 5 páginas e foi construído no Power BI sobre um modelo em esquema estrela com medidas em DAX. A versão interativa está em `powerbi/ecommerce.pbix` e a versão estática em [`powerbi/ecommerce.pdf`](powerbi/ecommerce.pdf). As páginas abaixo foram exportadas desse arquivo.

**Visão executiva.** KPIs principais, evolução mensal da receita e composição por categoria.

![Visão executiva](powerbi/dashboard_pagina2.png)

**Descontos.** Mostra o ponto ótimo de desconto e a perda de eficiência na faixa agressiva.

![Análise de descontos](powerbi/dashboard_pagina3.png)

**Eventos.** O efeito do Festival sobre o ticket médio, por categoria.

![Eventos](powerbi/dashboard_pagina4.png)

**Segmentação.** Premium contra Mass em receita, ticket e desconto.

![Segmentação](powerbi/dashboard_pagina5.png)

As medidas do modelo estão documentadas em [`powerbi/medidas_dax.md`](powerbi/medidas_dax.md).

## Stack e ferramentas

A análise exploratória e a investigação de preços foram feitas em Python (pandas, numpy, matplotlib, seaborn e statsmodels). Os dados foram modelados em PostgreSQL, rodando em um container Docker, com as perguntas de negócio respondidas por consultas que usam CTEs e funções de janela. O dashboard executivo foi construído no Power BI, com modelo em esquema estrela e medidas em DAX.

## Estrutura do repositório

```
.
├── data/
│   ├── raw/                  Base original (Kaggle), sem alteração
│   └── processed/            Base limpa, gerada na Etapa 1
├── notebooks/
│   ├── 01_Qualidade_Processamentos.ipynb   Limpeza e features
│   ├── 02_EDA.ipynb                         Análise exploratória
│   └── 03_Analise_Precificacao.ipynb        Decisão de pricing
├── sql/
│   ├── 01_setup.sql          Cria schemas, tabela e importa o CSV
│   ├── 02_business_questions.sql   Consultas das perguntas de negócio
│   ├── 03_views.sql          Views de consumo para o dashboard
│   └── docker-compose.yml    PostgreSQL pronto para subir
├── powerbi/
│   ├── ecommerce.pbix        Dashboard interativo (5 páginas)
│   ├── ecommerce.pdf         Versão estática do dashboard
│   ├── dashboard_pagina1-5.png   Páginas exportadas (usadas no README)
│   ├── medidas_dax.md         Documentação das 69 medidas DAX
│   └── planos_de_fundo/      Imagens de fundo das páginas
├── images/                   Gráficos gerados na EDA
├── docs/
│   └── insights_report.md    Relatório executivo de insights
├── requirements.txt
└── LICENSE
```

## Como reproduzir

1. Clone o repositório e entre na pasta do projeto.

2. Crie um ambiente virtual e instale as dependências:
   ```bash
   pip install -r requirements.txt
   ```

3. Rode os notebooks na ordem (01, depois 02 e 03). O notebook 01 gera a base limpa em `data/processed/`, usada por todo o resto.

4. (Opcional) Para a parte de SQL, suba o PostgreSQL e carregue os dados:
   ```bash
   cd sql
   docker compose up -d
   docker exec -it ecommerce_db psql -U analyst -d ecommerce -f /sql/01_setup.sql
   docker exec -it ecommerce_db psql -U analyst -d ecommerce -f /sql/02_business_questions.sql
   docker exec -it ecommerce_db psql -U analyst -d ecommerce -f /sql/03_views.sql
   ```

5. Abra `powerbi/ecommerce.pbix` no Power BI Desktop para explorar o dashboard. As medidas estão documentadas em `powerbi/medidas_dax.md`.

## Sobre os dados

A base tem 30.600 pedidos cobrindo 36 meses (janeiro de 2023 a dezembro de 2025), com informações de preço, desconto, receita, categoria, marca, cliente, região, evento de venda, concorrência e pressão de estoque. É um conjunto público, de perfil sintético, voltado para estudo de estratégia de preços. Por não conter custo nem margem, as conclusões falam em receita, e não em lucro.

## Limitações

A análise usa receita como métrica principal, porque não há dados de custo e margem. Os padrões observados são associações, e não relações de causa comprovada, então confirmá-los exigiria testes controlados. A base também não tem métricas de cliente, como custo de aquisição, recompra ou valor de vida. Os detalhes estão na seção de limitações do relatório de insights.

## Autor

João Pedro Brandão
