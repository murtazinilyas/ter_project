resource "random_password" "db_pass" { # Генерируем пароль для пользователя базы данных
  length      = 8
  special     = false
  min_upper   = 1
  min_lower   = 1
  min_numeric = 1
}