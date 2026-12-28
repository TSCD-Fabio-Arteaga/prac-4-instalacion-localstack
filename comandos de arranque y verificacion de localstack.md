# Comandos de arranque y verificación de LocalStack

Entorno: Windows 11, Git Bash, Docker 29.8.2, AWS CLI 2.36.44, LocalStack 2026.10.0.

## Requisitos previos

```bash
docker --version
aws --version
```

## Arranque

El comando del enunciado descarga la imagen, pero LocalStack se cierra con el código 55 (`License activation failed`), porque la versión actual exige un token:

```bash
docker run --rm -it -p 4566:4566 -p 4510-4559:4510-4559 localstack/localstack
```

Con un Auth Token de una cuenta gratuita de LocalStack sí arranca. El token se lee sin mostrarlo en pantalla y se pasa a Docker sin escribir su valor:

```bash
read -rs LOCALSTACK_AUTH_TOKEN && export LOCALSTACK_AUTH_TOKEN
docker run --rm -it -p 4566:4566 -p 4510-4559:4510-4559 -e LOCALSTACK_AUTH_TOKEN localstack/localstack
```

El arranque ha terminado cuando los logs muestran `Ready.`

## Verificación

En otra terminal:

```bash
docker ps
```

```text
CONTAINER ID   IMAGE                   COMMAND                  CREATED         STATUS                   PORTS                                                                                                                  NAMES
1a9390655ce4   localstack/localstack   "docker-entrypoint.sh"   2 minutes ago   Up 2 minutes (healthy)   0.0.0.0:4510-4559->4510-4559/tcp, [::]:4510-4559->4510-4559/tcp, 0.0.0.0:4566->4566/tcp, [::]:4566->4566/tcp   vibrant_jones
```

Comprobación del endpoint (salida vacía y código 0, porque no hay buckets):

```bash
aws --endpoint-url=http://localhost:4566 s3 ls
echo $?
```

## Arranque automatizado (R1)

`r1_p4_localstack.sh` arranca el contenedor en segundo plano, espera a `Ready.` y comprueba S3, DynamoDB y EC2. Necesita el token cargado en la sesión y que no haya otro LocalStack en marcha:

```bash
bash r1_p4_localstack.sh
```

Salida obtenida (tras el identificador del contenedor):

```text
Esperando a LocalStack...
Esperando a LocalStack...
Esperando a LocalStack...
Esperando a LocalStack...
Esperando a LocalStack...
Esperando a LocalStack...
LocalStack disponible
OK S3
OK DynamoDB
OK EC2
```

## Parada y limpieza

El contenedor se crea con `--rm` y sin volúmenes: al pararlo desaparecen también los recursos simulados.

```bash
docker stop localstack-p4
docker ps -a
unset LOCALSTACK_AUTH_TOKEN
echo ${LOCALSTACK_AUTH_TOKEN:-vacia}
```
