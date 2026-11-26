# FluxCP em desenvolvimento (Docker)

    cd fluxcp/dev && docker compose up --build

Abra http://localhost:8081. O tema `ragnaverse` é montado de `../themes/ragnaverse`.
Na primeira subida o container importa `main.sql`/`logs.sql` do rAthena e ajusta a configuração do FluxCP
(HTTP, sem BaseURI, banco `db`). Instalador: `/?module=install` (senha `dev`).
Somente desenvolvimento: senhas fixas, sem HTTPS, sem servidor de jogo (aparece offline).
