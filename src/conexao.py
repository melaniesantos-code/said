import psycopg

try:
    conn = psycopg.connect(
        dbname="said_db",
        host="localhost",
        port=5432,
        password="123456789",
        user="postgres"
    )

    cur = conn.cursor()

    nome = "Facas"

    cur.execute("INSERT INTO grupos (nome) VALUES (%s)",(nome,))
    cur.execute("SELECT * FROM grupos;")
    print(cur.fetchall())

    # conn.commit()

    cur.close()
    conn.close()

except psycopg.Error as erro:
    print(f"Não foi possível fazer a conexão: {erro}")
