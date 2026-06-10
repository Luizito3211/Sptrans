# SPTrans Eco-Monitor

Protótipo Flask + Supabase para consulta ambiental de árvores, flora e compensação de carbono em terminais e corredores da SPTrans.

## Estrutura

- `schema.sql`: script para criar tabelas, relacionamentos, índices e dados iniciais no Supabase.
- `app.py`: aplicação Flask com consulta e filtros por zona/status.
- `templates/index.html`: dashboard responsivo em HTML com Tailwind CSS via CDN.
- `.env.example`: modelo das variáveis de ambiente.
- `requirements.txt`: dependências Python.

## Como rodar

1. Execute o conteúdo de `schema.sql` no SQL Editor do Supabase.
2. Crie um arquivo `.env` a partir de `.env.example` e preencha:

```env
SUPABASE_URL=https://seu-projeto.supabase.co
SUPABASE_KEY=sua-chave-anon-ou-service-role
FLASK_ENV=development
FLASK_DEBUG=1
```

3. Instale as dependências:

```bash
pip install -r requirements.txt
```

4. Inicie a aplicação:

```bash
python app.py
```

5. Acesse `http://localhost:5000`.

## Deploy na Vercel

1. Suba o projeto para um repositório no GitHub.
2. Importe o repositório na Vercel.
3. Em `Settings > Environment Variables`, cadastre:

```env
SUPABASE_URL=https://seu-projeto.supabase.co
SUPABASE_KEY=sua-chave-anon-ou-service-role
```

4. Faça o deploy normalmente. A Vercel usará `api/index.py` como entrada serverless para o Flask.
