import os
from datetime import date, datetime

from dotenv import load_dotenv
from flask import Flask, render_template, request
from supabase import Client, create_client


load_dotenv()

app = Flask(__name__)

ZONAS = ["Centro", "Norte", "Sul", "Leste", "Oeste"]
STATUS_SAUDE = ["Excelente", "Alerta", "Crítico"]


def get_supabase_client() -> Client:
    """Cria o cliente Supabase a partir das variáveis de ambiente."""
    supabase_url = os.getenv("SUPABASE_URL")
    supabase_key = os.getenv("SUPABASE_KEY")

    if not supabase_url or not supabase_key:
        raise RuntimeError(
            "Configure SUPABASE_URL e SUPABASE_KEY no arquivo .env antes de iniciar a aplicação."
        )

    return create_client(supabase_url, supabase_key)


def format_date(value):
    """Formata datas vindas do Supabase para o padrão brasileiro."""
    if not value:
        return "-"

    if isinstance(value, date):
        return value.strftime("%d/%m/%Y")

    try:
        return datetime.fromisoformat(str(value)).strftime("%d/%m/%Y")
    except ValueError:
        return str(value)


@app.route("/")
def index():
    zona_filtro = request.args.get("zona", "").strip()
    status_filtro = request.args.get("status", "").strip()

    query = (
        get_supabase_client()
        .table("registro_plantio")
        .select(
            "id, data_plantio, status_saude, "
            "terminais_rotas!inner(nome_local, zona), "
            "especies_flora!inner(nome_popular, nome_cientifico, capacidade_co2)"
        )
        .order("data_plantio", desc=True)
    )

    if zona_filtro:
        query = query.eq("terminais_rotas.zona", zona_filtro)

    if status_filtro:
        query = query.eq("status_saude", status_filtro)

    response = query.execute()
    registros = response.data or []

    total_registros = len(registros)
    total_excelentes = sum(1 for item in registros if item.get("status_saude") == "Excelente")
    total_alertas = sum(1 for item in registros if item.get("status_saude") == "Alerta")
    total_criticos = sum(1 for item in registros if item.get("status_saude") == "Crítico")

    return render_template(
        "index.html",
        registros=registros,
        zonas=ZONAS,
        status_opcoes=STATUS_SAUDE,
        zona_filtro=zona_filtro,
        status_filtro=status_filtro,
        total_registros=total_registros,
        total_excelentes=total_excelentes,
        total_alertas=total_alertas,
        total_criticos=total_criticos,
        format_date=format_date,
    )


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=os.getenv("FLASK_DEBUG") == "1")
