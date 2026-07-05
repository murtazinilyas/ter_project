# Итоговый проект модуля «Облачная инфраструктура. Terraform» Муртазин И.А. FOPS-42 SHTER-30

## Документация инфраструктуры:

### Требования

| Имя | Версия |
|-----|--------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >1.12.0 |

### Используемые провайдеры

| Имя | Версия |
|-----|--------|
| <a name="provider_docker"></a> [docker](#provider\_docker) | 4.5.0 |
| <a name="provider_local"></a> [local](#provider\_local) | 2.9.0 |
| <a name="provider_random"></a> [random](#provider\_random) | 3.9.0 |
| <a name="provider_template"></a> [template](#provider\_template) | 2.2.0 |
| <a name="provider_yandex"></a> [yandex](#provider\_yandex) | 0.213.0 |

### Ресурсы

| Имя | Тип | Описание |
|-----|-----|----------|
| [random_password.db_pass](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource | Создаем пароль для базы данных |
| [yandex_container_registry_iam_binding.puller](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/container_registry_iam_binding) | resource | Задаем права доступа для скачивания контейнера из своего container registry |
| [yandex_mdb_mysql_cluster.project_db_cluster](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/mdb_mysql_cluster) | resource | Создаем кластер базы данных |
| [yandex_mdb_mysql_database.project_db_database](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/mdb_mysql_database) | resource | Создаем базу данных |
| [yandex_mdb_mysql_user.project_db_user](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/mdb_mysql_user) | resource | Создаем пользователя для базы данных |
| [docker_compose.project-app](https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs/resources/compose) | resource | Запускаем приложение на удаленном хосте приложение с помощью docker |
| [local_file.env](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file) | resource | Создаем файл .env для приложения |
| [template_file.cloudinit](https://registry.terraform.io/providers/hashicorp/template/latest/docs/data-sources/file) | data source | Создаем файл cloud-init для удаленного хоста |

### Используемые модули

| Имя | Источник | Описание |
|-----|----------|----------|
| <a name="module_project_vms"></a> [project\_vms](#module\_project\_vms) | ./vm | Создаем виртуальные машины, копируем файлы конфигурации nginx и haproxy, compose.yaml и proxy.yaml для ручного перезапуска приложения с вм в дальнейшем |
| <a name="module_vpc"></a> [vpc](#module\_vpc) | ./vpc | Создаем виртуальную сеть, подсети и группы безопасности |

### Переменные

| Имя | Описание | Тип | Значение по умолчанию |
|-----|----------|-----|-----------------------|
| <a name="input_db_disk_size"></a> [db\_disk\_size](#input\_db\_disk\_size) | Размер диска базы данных в ГиБ | `number` | `10` |
| <a name="input_db_disk_type"></a> [db\_disk\_type](#input\_db\_disk\_type) | Тип диска базы данных | `string` | `"network-ssd"` |
| <a name="input_db_name"></a> [db\_name](#input\_db\_name) | Имя базы данных. Если будем использовать переменную var.env\_name, мы не сможем создать базу данных с таким именем | `string` | `"mia_project_db"` |
| <a name="input_db_preset_id"></a> [db\_preset\_id](#input\_db\_preset\_id) | Указываем процессор и количество оперативной памяти для базы данных | `string` | `"s4a-c2-m8"` |
| <a name="input_db_version"></a> [db\_version](#input\_db\_version) | Версия MySQL | `string` | `"8.0"` |
| <a name="input_env_name"></a> [env\_name](#input\_env\_name) | Имя проекта | `string` | `"mia-project"` |
| <a name="input_ingress_ports"></a> [ingress\_ports](#input\_ingress\_ports) | Входящие порты. Порт 8090 добавлен для доступа к приложению, порты 80 и 443 исключены | `map(string)` | <pre>{<br/>  "App access": "8090",<br/>  "SSH access": "22"<br/>}</pre> |
| <a name="input_path_to_app"></a> [path\_to\_app](#input\_path\_to\_app) | Путь до настроек nginx и haproxy, compose.yaml и proxy.yaml | `string` | `"/home/van/ter-homeworks/ter_project/app"` |
| <a name="input_private_key"></a> [private\_key](#input\_private\_key) | Путь до приватного SSH ключа | `string` | `"~/.ssh/id_ed25519"` |
| <a name="input_public_key"></a> [public\_key](#input\_public\_key) | Путь до публичного SSH ключа | `string` | `"~/.ssh/id_ed25519.pub"` |
| <a name="input_username"></a> [username](#input\_username) | Имя пользователя | `string` | `"user"` |

---

Собрал образ приложения написав Docker-file:

```Dockerfile
FROM python:3.12-slim AS builder

#  Ваш код здесь #
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

FROM python:3.12-slim AS worker

WORKDIR /app
COPY --from=builder /root/.local /root/.local
ENV PATH=/root/.local/bin:$PATH
COPY . .
EXPOSE 5000

# Запускаем приложение с помощью uvicorn, делая его доступным по сети
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "5000"]
```

Загрузил образ в свой Yandex Container Registry:

![cr_project_app](https://github.com/murtazinilyas/ter_project/blob/main/Screenshots/cr_project_app.png)

Инфраструктура создана и настроена корректно, Dockerfile и Docker Compose написаны правильно и применены для сборки и развертывания приложения, web-приложение доступно на порту 8090, база данных подключена и принимает информацию от приложения:

![инфраструктура и приложение работают исправно](https://github.com/murtazinilyas/ter_project/blob/main/Screenshots/PROFIT.png)

State хранится удаленно:

![s3](https://github.com/murtazinilyas/ter_project/blob/main/Screenshots/s3.png)

З.Ы.

Хотел сделать так, чтобы создавался Yandex Container Registry, образ приложения создавался и пушился в реестр одним ```terraform apply```, но столкнулся с проблемой, что при повторном запуске ```terraform apply``` после ```terraform destroy``` новый образ не хотел пушиться в новый реестр, а использовал registry_id старого. Убил целый день на решение данной проблемы, выхода из нее не нашел.
