#!/bin/bash

ENDPOINT=http://localhost:4566
NOMBRE=localstack-p4
MAX_INTENTOS=30

comprobar() {
  local servicio=$1; shift
  if aws --endpoint-url=$ENDPOINT "$@" > /dev/null 2>&1; then
    echo "OK $servicio"
  else
    echo "FALLO $servicio"
  fi
}

if [ -z "$LOCALSTACK_AUTH_TOKEN" ]; then
  echo "Falta la variable LOCALSTACK_AUTH_TOKEN"
  exit 1
fi

if [ -n "$(docker ps -q --filter ancestor=localstack/localstack)" ]; then
  echo "Ya hay un LocalStack en ejecucion. Paralo antes de lanzar el script."
  exit 1
fi

docker run -d --rm --name $NOMBRE -p 4566:4566 \
  -e LOCALSTACK_AUTH_TOKEN localstack/localstack \
  || { echo "No se pudo arrancar LocalStack (puerto 4566 ocupado?)"; exit 1; }

intentos=0
until docker logs $NOMBRE 2>&1 | grep -q "Ready."; do
  intentos=$((intentos + 1))
  if [ $intentos -ge $MAX_INTENTOS ]; then
    echo "LocalStack no arranco a tiempo"
    exit 1
  fi
  echo "Esperando a LocalStack..."
  sleep 2
done
echo "LocalStack disponible"

comprobar S3 s3 ls
comprobar DynamoDB dynamodb list-tables
comprobar EC2 ec2 describe-instances
