#!/bin/bash

docker stop javaDB 2>/dev/null
docker rm javaDB 2>/dev/null

# Run Oracle container
docker run --name javaDB -d -p 1521:1521 -e ORACLE_PASSWORD=api_test gvenzl/oracle-free

# Copy SQL scripts into container
docker cp create_user.sql javaDB:/tmp/create_user.sql
docker cp init.sql javaDB:/tmp/init.sql
echo "Waiting for Oracle to be ready..."
until docker logs javaDB 2>&1 | grep -q "DATABASE IS READY TO USE"; do
  sleep 2
done
echo "Oracle is ready!"

docker exec -it javaDB sqlplus sys/api_test@localhost:1521/FREE as sysdba @/tmp/create_user.sql

sleep 2

docker exec -it javaDB sqlplus api_test/api_test@localhost:1521/FREE @/tmp/init.sql
sleep 1

echo "Setup complete. You can now connect with: api_test/api_test@localhost:1521/FREEPDB1"

