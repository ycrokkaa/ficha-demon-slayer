# Colocar a ficha no ar com login Google (Supabase)

O site é estático (HTML + JS). O Supabase cuida do **login com Google** e do **banco Postgres**.
O Supabase **não hospeda o HTML** (o Storage dele entrega .html como texto puro), então o site vai num host estático grátis: Cloudflare Pages, Netlify ou GitHub Pages.

## Arquivos
- `index.html`: a ficha.
- `data.js` e `data.json`: habilidades, respirações e treinamentos do livro (o data.js permite abrir o index.html direto do computador).
- `config.js`: **você preenche** a URL e a chave do seu projeto Supabase.
- `supabase.js`: biblioteca oficial supabase-js v2 (MIT, licença em `supabase-LICENSE.txt`), incluída para o site não depender de CDN.
- `supabase.sql`: cria a tabela `fichas` com segurança por linha (cada conta só vê as próprias fichas).

## Passo a passo (uns 20 minutos)
1. **Criar o projeto** em supabase.com (plano Free serve).
2. **Banco:** SQL Editor > New query > cole o conteúdo de `supabase.sql` > Run.
3. **Google Cloud** (console.cloud.google.com):
   - Crie um projeto, configure a tela de consentimento OAuth (tipo Externo) e publique-a.
   - Em *Clients* crie um **OAuth client ID** do tipo **Web application**.
   - *Authorized JavaScript origins*: o endereço do seu site (ex.: `https://minha-ficha.pages.dev`).
   - *Authorized redirect URIs*: a Callback URL que aparece no Supabase em Authentication > Providers > Google (formato `https://SEU-PROJETO.supabase.co/auth/v1/callback`).
4. **Supabase > Authentication > Providers > Google:** ative e cole o Client ID e o Client Secret.
5. **Supabase > Authentication > URL Configuration:** em *Site URL* coloque o endereço do site e adicione o mesmo em *Redirect URLs*.
6. **config.js:** cole a Project URL e a chave publishable/anon (Project Settings > API). Essa chave é pública por natureza; quem protege os dados é o RLS do passo 2. **Nunca** coloque a `service_role`/secret key aqui.
7. **Publicar:** envie a pasta inteira para o host (no Netlify dá para arrastar a pasta; no Cloudflare Pages use "Upload assets").

Sem `config.js` preenchido, o site continua funcionando sem login, salvando só no navegador.

## Campanhas e escudo do mestre
- Na aba **Campanhas**, quem cria a campanha vira o mestre dela e recebe um **link de convite**.
- Quem abre o link entra com o Google e escolhe qual ficha entra na campanha.
- Só o mestre vê o **escudo**: vida, PE, Defesa, TRs e exaustão das fichas ao vivo (atualiza a cada 10 s), rastreador de iniciativa com contagem até o sol raiar, calculadora da CD do Golpe Final e as regras rápidas (condições, ferimentos, exaustão, Portas da Morte, regeneração de Oni).
- O mestre só **lê** as fichas; não consegue editar. Isso é garantido pelo banco (RLS), não só pela tela.
- Atualizou o site? Rode o `supabase.sql` inteiro de novo: ele é seguro para rodar mais de uma vez e cria as tabelas novas.

## Como o salvamento funciona
- A ficha salva sozinha 0,7 s depois de cada mudança, no navegador e no banco.
- Ao entrar pela primeira vez, as fichas que já estavam no navegador vão para a conta.
- Em outro aparelho, vale a versão editada por último.
- Ao sair, as fichas são removidas do navegador (continuam no banco).

## Limites que você precisa saber
- **Plano Free do Supabase pausa o projeto depois de 7 dias sem uso.** Os dados não somem; alguém entra no painel do Supabase e clica em "Resume project". Enquanto estiver pausado, ninguém consegue entrar, mas a ficha local continua abrindo.
- Se duas abas editarem a mesma ficha ao mesmo tempo, a última a salvar vence.
