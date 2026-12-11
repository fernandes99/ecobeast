# 04. Comprar Pérolas pelo Google Play

- **Status:** código pronto; o plugin, a Play Console e a chave no Render ficam para as últimas etapas, antes de publicar o app
- **Depende de:** [01](01-pearl-balance.md), [02](02-pearl-hud.md), [release-flow](../release-flow/README.md)

## Contexto

Até aqui, as Pérolas só vêm da rota de teste. Esta fase liga o pagamento de verdade no Android: o jogador escolhe um pacote, paga pelo Google Play e o servidor confere a compra com o Google antes de dar as Pérolas.

## O que o dono precisa ter antes

Nada disso entra no repositório:

1. A conta de desenvolvedor no Google Play Console, que tem uma taxa única.
2. O perfil de pagamentos (a conta de comerciante) ligado a ela.
3. O app enviado pelo menos ao teste interno, com o próprio dono como testador.
4. Os produtos de compra única, um por pacote, criados na Play Console. O id de cada um é o `product_id` da tabela `pearl_packs`.
5. Uma conta de serviço do Google Cloud com acesso à Google Play Android Developer API, convidada na Play Console. A chave dela vai numa variável de ambiente do Render, nunca no repositório.

## Escopo

- O plugin oficial de pagamentos do Google Play para o Godot 4, na exportação Android.
- O catálogo `pearl_packs`.
- `server/src/pearls/`: a rota da compra e a checagem dos reembolsos.
- No jogo, a tela dos pacotes, que o "+" do saldo da Loja abre.

## Fora do escopo

- O iPhone.
- Pacotes com itens, assinaturas e passe.

## Requisitos

**Os pacotes**

- **RF-01:** a tabela `pearl_packs` no catálogo, com `id`, `product_id` (único), `pearls` (`CHECK ≥ 1`), `bonus_pearls` (`CHECK ≥ 0`) e `sort_order`. O preço não fica no banco: ele vem do Google, já na moeda do país do jogador.

**A compra**

- **RF-02:** o jogo pede os pacotes ao Google pelo plugin e mostra cada um com o preço que o Google devolve.
- **RF-03:** depois do pagamento, o jogo manda `product_id` e `purchase_token` para `POST /v1/me/pearls/purchase`.
- **RF-04:** o servidor consulta a compra na API do Google. Ele só dá as Pérolas se a compra estiver paga, for daquele produto e ainda não tiver sido consumida. Então soma `pearls + bonus_pearls` com uma linha `purchase` que guarda o `orderId` em `store_order_id`, e marca a compra como consumida no Google.
- **RF-05:** a mesma compra mandada duas vezes dá as Pérolas uma vez só, pelo `store_order_id` único entre as linhas `purchase`: o servidor olha o histórico antes de consultar o Google, e a segunda resposta devolve o `player` sem erro.
- **RF-06:** se o jogo fechar entre pagar e avisar o servidor, ao abrir de novo ele pede ao Google as compras ainda não consumidas e manda cada uma ao servidor.

**Os reembolsos**

- **RF-07:** uma vez por dia, o servidor lê as compras canceladas ou reembolsadas pela Voided Purchases API do Google. Para cada uma que ainda não tem linha `refund`, ele tira as Pérolas, até o saldo chegar a 0, e grava a linha `refund` com o mesmo `store_order_id`. Se o saldo não bastar, a linha registra o valor inteiro, e o saldo fica em 0.

## Critérios de aceite

- [ ] No teste interno, comprar o menor pacote soma as Pérolas e grava a linha `purchase`. (No e2e, com a Google Play falsa: passa.)
- [x] Mandar o mesmo `purchase_token` duas vezes não soma de novo. (e2e, também com os dois avisos ao mesmo tempo.)
- [x] Um token falso ou de outro produto dá 400 e não soma nada. (e2e.)
- [ ] Fechar o jogo logo depois de pagar e abrir de novo entrega as Pérolas. (Só no celular, com o plugin.)
- [ ] Reembolsar a compra na Play Console tira as Pérolas na checagem do dia seguinte. (A conta do estorno passa no e2e; falta a Voided Purchases API de verdade.)
- [x] Nenhuma chave do Google no repositório.

## O que mudou na implementação

- **O "+" fica no saldo da Loja,** não na pílula da Home: a pílula das Pérolas da Home já abre a Loja no filtro Pérolas (fase 3), e de lá o saldo, com o "+", abre o `PearlPacksPanel`.
- **O servidor consulta o Google antes do histórico:** o `store_order_id` é o `orderId`, que só o Google dá; o token sozinho não diz o pedido. A segunda resposta continua devolvendo o `player` sem erro, e ainda tenta consumir a compra, se o consumo da primeira falhou. A mesma compra mandada por outro Domador dá 400.
- **Quantidade:** uma compra de quantidade N (a Google Play deixa o jogador comprar mais de uma de uma vez) soma o pacote N vezes e guarda o `quantity` na linha.
- **Pagamento pendente** (boleto, por exemplo) dá 400 "O pagamento dessa compra ainda não foi concluído."; o jogo manda de novo na próxima abertura.
- **Sem a chave,** a rota responde 503 "A compra de Pérolas ainda não está disponível." e a checagem de reembolsos não roda.
- **A checagem de reembolsos** roda 1 minuto depois de o servidor subir e depois a cada 24 h, olhando os últimos 30 dias (o que a Voided Purchases API guarda). Como o Render dorme sem uso, rodar ao acordar cobre os dias parados; rodar de novo não estorna duas vezes.
- **Sem dependência nova:** o servidor assina o JWT da conta de serviço com o `jose`, que já usava, e fala com a API por `fetch` (`server/src/pearls/google-play.ts`). Os testes trocam a `GooglePlayApi` por uma falsa (`test/pearls.e2e-spec.ts`).
- **O plugin não foi baixado:** baixar arquivos pede o ok do dono. O `PearlStore` foi escrito pelo LEIA-ME do plugin oficial (a classe `BillingClient`, os sinais `connected`, `query_product_details_response`, `query_purchases_response` e `on_purchase_updated`, e as chaves `product_details`, `purchases`, `purchase_token`, `product_ids` e `purchase_state`). Ao instalar, confira esses nomes na versão baixada; tudo o que fala com o plugin está nesse arquivo.

## O que falta o dono fazer

O dono decidiu em 2026-12-11 deixar isto para as últimas etapas, antes da publicação: a conta de desenvolvedor da Play Console custa US$ 25, e os produtos só se criam com ela e com o app já enviado.

1. Baixar o plugin oficial [godot-google-play-billing](https://github.com/godot-sdk-integrations/godot-google-play-billing) para o Godot 4, pôr a pasta em `client/addons/GodotGooglePlayBilling/`, ligar em Projeto > Configurações do Projeto > Plugins e marcar o plugin na exportação Android.
2. Os itens de "O que o dono precisa ter antes", lá em cima, e criar os 4 produtos com os ids de `pearl_packs` (`pearls_50`, `pearls_100`, `pearls_250` e `pearls_500`, a revisar), com os preços em reais.
3. No Render, pôr `GOOGLE_PLAY_PACKAGE_NAME` (`com.ecobeast.game`) e `GOOGLE_PLAY_SERVICE_ACCOUNT` (o JSON da chave, ou ele em base64).
4. No teste interno, conferir os critérios que ficaram abertos.

## Em aberto

- Os pacotes e os valores em reais (do dono). A proposta do banco: 50 Pérolas; 100 + 10; 250 + 40; 500 + 100. Para preços, uma ideia: R$ 4,99, R$ 9,99, R$ 24,99 e R$ 49,99.
