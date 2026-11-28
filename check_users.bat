@echo off
set PGPASSWORD=root
"C:\Program Files\PostgreSQL\18\bin\psql.exe" -U postgres -h localhost -p 5432 -d crm_db -c "SELECT id, email, password FROM users;"
