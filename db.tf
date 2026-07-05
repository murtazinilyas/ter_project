resource "yandex_mdb_mysql_cluster" "project_db_cluster" { # Создаем кластер базы данных MySQL для приложения
  name        = "${var.env_name}-mysql-cluster"
  environment = "PRESTABLE" 
  network_id  = module.vpc.network_id 
  version     = var.db_version

  resources {
    resource_preset_id = var.db_preset_id 
    disk_type_id       = var.db_disk_type
    disk_size          = var.db_disk_size
  }

  host {
    zone      = module.vpc.zone[0]
    subnet_id = module.vpc.subnet_id[0]
  }

  security_group_ids = module.vpc.security_group_ids

}

resource "yandex_mdb_mysql_database" "project_db_database" { # Создаем базу данных MySQL в кластере для приложения
  cluster_id = yandex_mdb_mysql_cluster.project_db_cluster.id
  name       = "${var.db_name}"
}

resource "yandex_mdb_mysql_user" "project_db_user" { # Создаем пользователя MySQL в кластере для приложения
  cluster_id = yandex_mdb_mysql_cluster.project_db_cluster.id
  name       = "project_${var.db_name}"
  password   = random_password.db_pass.result

  permission {
    database_name = yandex_mdb_mysql_database.project_db_database.name
    roles         = ["ALL"] 
  }
}

resource "local_file" "env" { # Создаем файл .env для работы приложения с кластером баз данных и скачивания docker-образа приложения из собственного Yandex Container Registry
  content  = <<-XYZ
  MYSQL_HOST=${yandex_mdb_mysql_cluster.project_db_cluster.host[0].fqdn}
  MYSQL_DATABASE=${yandex_mdb_mysql_database.project_db_database.name}
  MYSQL_USER=${yandex_mdb_mysql_user.project_db_user.name}
  MYSQL_PASSWORD=${yandex_mdb_mysql_user.project_db_user.password}
  REGISTRY_ID=${local.registry_id}
  XYZ
  filename = "./app/.env"
}