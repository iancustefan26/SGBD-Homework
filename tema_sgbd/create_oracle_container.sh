#!/bin/bash

docker stop oracle-student 2>/dev/null
docker rm oracle-student 2>/dev/null

docker run --name oracle-student -d -p 1521:1521 -e ORACLE_PASSWORD=student gvenzl/oracle-free

docker cp create_user_student.sql oracle-student:/tmp/
docker cp script_populare_student.sql oracle-student:/tmp/

echo "Waiting for Oracle to be ready..."
until docker logs oracle-student 2>&1 | grep -q "DATABASE IS READY TO USE"; do
  sleep 2
done
echo "Oracle is ready!"


docker exec -it oracle-student sqlplus sys/student as sysdba @/tmp/create_user_student.sql
sleep 1
docker exec -it oracle-student sqlplus student/student@localhost:1521/FREE @/tmp/script_populare_student.sql

echo "For more info about the docker image: https://hub.docker.com/r/gvenzl/oracle-free"
echo "Connect with student/student"