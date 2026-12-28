# Pruebas de servicios simulados en LocalStack

Pruebas ejecutadas con LocalStack en marcha y la configuración de `configuracion del perfil local.md`. La cuenta `000000000000` y los identificadores son ficticios, generados por LocalStack.

## S3

```bash
aws s3 ls
echo $?
```

```text
0
```

No hay buckets, así que la lista está vacía. El código 0 indica que LocalStack respondió.

## EC2

```bash
aws ec2 run-instances \
    --image-id ami-12345678 \
    --count 1 \
    --instance-type t2.micro
```

Extracto de la salida (`...` marca lo omitido):

```text
{
    "ReservationId": "r-8db854cb22ba1ced6",
    "OwnerId": "000000000000",
    "Groups": [],
    "Instances": [
        {
            "Architecture": "x86_64",
            ...
            "EbsOptimized": false,
            "Hypervisor": "xen",
            ...
```

Listado de las instancias simuladas:

```bash
aws ec2 describe-instances
```

La salida contiene las reservas creadas en el emulador, con la misma estructura. No se inicia ninguna máquina virtual.

Antes de añadir `ec2` a la sección `services` de la configuración, `run-instances` falló con `AuthFailure` (código 254), porque la petición iba a AWS real.

## DynamoDB: tabla de la guía

```bash
aws dynamodb create-table \
    --table-name MiTabla \
    --attribute-definitions \
        AttributeName=Id,AttributeType=S \
    --key-schema \
        AttributeName=Id,KeyType=HASH \
    --provisioned-throughput \
        ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --endpoint-url=http://localhost:4566

aws dynamodb put-item \
    --table-name MiTabla \
    --item '{"Id": {"S": "1"}, "Nombre": {"S": "Alice"}}' \
    --endpoint-url=http://localhost:4566

aws dynamodb list-tables --endpoint-url=http://localhost:4566
```

```json
{
    "TableNames": [
        "MiTabla"
    ]
}
```

```bash
aws dynamodb get-item \
    --table-name MiTabla \
    --key '{"Id": {"S": "1"}}' \
    --endpoint-url=http://localhost:4566
```

```json
{
    "Item": {
        "Id": {
            "S": "1"
        },
        "Nombre": {
            "S": "Alice"
        }
    }
}
```

## DynamoDB: tabla propia con tres ítems (R2)

```bash
aws dynamodb create-table \
    --table-name Asignaturas \
    --attribute-definitions AttributeName=Codigo,AttributeType=S \
    --key-schema AttributeName=Codigo,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --endpoint-url=http://localhost:4566

aws dynamodb describe-table --table-name Asignaturas \
    --query Table.TableStatus --output text \
    --endpoint-url=http://localhost:4566
```

```text
ACTIVE
```

```bash
aws dynamodb put-item --table-name Asignaturas \
    --item '{"Codigo": {"S": "SER01"}, "Nombre": {"S": "Servicios en la nube"}, "Creditos": {"N": "6"}}' \
    --endpoint-url=http://localhost:4566

aws dynamodb put-item --table-name Asignaturas \
    --item '{"Codigo": {"S": "EST02"}, "Nombre": {"S": "Estadistica"}, "Creditos": {"N": "6"}}' \
    --endpoint-url=http://localhost:4566

aws dynamodb put-item --table-name Asignaturas \
    --item '{"Codigo": {"S": "PRO03"}, "Nombre": {"S": "Programacion"}, "Creditos": {"N": "4"}}' \
    --endpoint-url=http://localhost:4566

aws dynamodb scan --table-name Asignaturas --select COUNT \
    --endpoint-url=http://localhost:4566
```

```json
{
    "Count": 3,
    "ScannedCount": 3,
    "ConsumedCapacity": null
}
```

```bash
aws dynamodb get-item --table-name Asignaturas \
    --key '{"Codigo": {"S": "EST02"}}' \
    --endpoint-url=http://localhost:4566
```

```json
{
    "Item": {
        "Codigo": {
            "S": "EST02"
        },
        "Creditos": {
            "N": "6"
        },
        "Nombre": {
            "S": "Estadistica"
        }
    }
}
```
