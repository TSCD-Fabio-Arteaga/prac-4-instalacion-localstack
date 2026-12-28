# Configuración del perfil local de AWS CLI

Todas las credenciales son ficticias: LocalStack acepta cualquier valor y se usa el literal `test`.

## `~/.aws/credentials`

```ini
[default]
aws_access_key_id=test
aws_secret_access_key=test
aws_session_token=test
[tscd-lab]
aws_access_key_id=test
aws_secret_access_key=test
aws_session_token=test
```

## `~/.aws/config`

Perfil por defecto, con el que se ejecutaron las pruebas. La sección `services` dirige S3 y EC2 a LocalStack:

```ini
[default]
region = us-east-1
output = json
services = lstack-local

[services lstack-local]
s3 =
  endpoint_url = http://localhost:4566
ec2 =
  endpoint_url = http://localhost:4566
```

Perfil propio del laboratorio:

```ini
[profile tscd-lab]
region = us-east-1
output = json
```

`tscd-lab` no declara endpoints, y DynamoDB no está en la sección `services`. En ambos casos hay que añadir `--endpoint-url=http://localhost:4566` al comando; sin él, la petición iría a AWS real.

## Por qué no se usa el bloque `s3` del enunciado

Con `endpoint_url` dentro de un bloque `s3 =` del perfil, `aws s3 ls` devolvió `InvalidAccessKeyId`. Ese error solo puede venir de AWS real, así que el bloque no redirigía la petición. La sección `services` sí lo hace.

## Restauración al terminar

Se dejaron sin valor las claves de `credentials` y se quitaron de `config` la clave `services` y la sección `[services lstack-local]`.
