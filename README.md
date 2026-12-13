# BookSpace — книжковий простір

## Про проєкт

BookSpace — навчальний вебсайт, розроблений у межах
розрахунково-графічної роботи з дисципліни
«Операційні системи».

Авторка: Даша Гончарук
Група: ПП-25
Університет: Національний університет «Львівська політехніка»
Рік: 2026

## Мета роботи

Дослідження особливостей розгортання контейнеризованого
вебзастосунку в операційних системах Ubuntu та Windows,
налаштування мережевої взаємодії, HTTPS, збереження
даних та автоматизації оновлення SSL-сертифікатів.

## Використані технології

- Ubuntu 22.04.5 LTS
- Windows 11
- Oracle VirtualBox
- Docker Engine
- Docker Desktop
- Docker Compose
- WordPress
- PHP 8.3 FPM
- MySQL 8.4
- Nginx
- OpenSSL
- Bash
- PowerShell
- Cron
- Windows Task Scheduler
- Git та GitHub

## Архітектура застосунку

Клієнт -> Nginx -> WordPress / PHP-FPM -> MySQL

Застосунок складається з трьох Docker-контейнерів:

| Контейнер | Призначення |
|---|---|
| webserver-honcharuk | Вебсервер Nginx, HTTP та HTTPS |
| wordpress-honcharuk | CMS WordPress та PHP-FPM |
| db-honcharuk | База даних MySQL |

Контейнери взаємодіють через внутрішню мережу
Docker типу bridge — app-network.

Для постійного збереження даних використовуються
іменовані томи wordpress та dbdata.

## Структура репозиторію

- docker-compose.yml — конфігурація Windows
- nginx-conf/ — конфігурація Nginx
- scripts/renew-cert.ps1 — оновлення SSL на Windows
- scripts/openssl.cnf — конфігурація OpenSSL
- ubuntu/ — реалізація проєкту для Ubuntu
- ubuntu/scripts/renew-cert.sh — оновлення SSL на Ubuntu
- .env.example — шаблон змінних середовища
- .gitignore — виключення конфіденційних файлів
- .dockerignore — виключення файлів із контексту збірки

## Мережеві налаштування

| Система | IP-адреса |
|---|---|
| Windows | 192.168.50.1 |
| Ubuntu | 192.168.50.10 |
| Підмережа | 192.168.50.0/24 |
| HTTP | 80 |
| HTTPS | 443 |

Для мережевої взаємодії використано Host-only
Adapter у VirtualBox.

Доступ Ubuntu до Інтернету забезпечує адаптер NAT.
Для вхідних запитів на Windows створено окремі
правила брандмауера.

## Налаштування перед запуском

1. Встановити Docker та Docker Compose.
2. Створити файл .env на основі .env.example.
3. Замінити демонстраційні паролі власними.
4. Створити каталог nginx-conf/certs.
5. Створити приватний RSA-ключ та самопідписний
   SSL-сертифікат через OpenSSL.
6. Налаштувати локальний домен dasha-honcharuk.local.
7. Перевірити відповідність IP-адрес у конфігурації.

На Windows конфігурація використовує адреси
127.0.0.1 та 192.168.50.1.
Якщо Host-only адаптер відсутній, необхідно
прибрати відповідні прив'язки портів або змінити адреси.

## Створення сертифіката на Windows

Виконати в PowerShell із кореневої папки проєкту.
Шлях до openssl.exe необхідно адаптувати до системи.

    Copy-Item .env.example .env
    New-Item -ItemType Directory -Force nginx-conf/certs
    $openssl = "F:\Git\ucrt64\bin\openssl.exe"
    & $openssl genrsa -out nginx-conf/certs/dasha-honcharuk.key 2048
    & $openssl req -new -x509 -key nginx-conf/certs/dasha-honcharuk.key -out nginx-conf/certs/dasha-honcharuk.crt -days 365 -config scripts/openssl.cnf -subj "/CN=dasha-honcharuk.local" -addext "subjectAltName=DNS:dasha-honcharuk.local,DNS:www.dasha-honcharuk.local"

Після створення .env обов'язково змінити паролі.

## Запуск на Windows

У PowerShell:

    docker compose config --quiet
    docker compose pull
    docker compose up -d
    docker compose ps

## Запуск на Ubuntu

Перейти до каталогу ubuntu та виконати:

    cp .env.example .env
    mkdir -p nginx-conf/certs
    openssl genrsa -out nginx-conf/certs/dasha-honcharuk.key 2048
    chmod 600 nginx-conf/certs/dasha-honcharuk.key
    openssl req -new -x509 -key nginx-conf/certs/dasha-honcharuk.key -out nginx-conf/certs/dasha-honcharuk.crt -days 365 -subj "/CN=dasha-honcharuk.local" -addext "subjectAltName=DNS:dasha-honcharuk.local,DNS:www.dasha-honcharuk.local"

Змінити паролі у файлі .env та виконати:

    sudo docker compose config --quiet
    sudo docker compose pull
    sudo docker compose up -d
    sudo docker compose ps

## Локальний домен

Адреса вебсайту:

https://dasha-honcharuk.local

Адміністративна панель:

https://dasha-honcharuk.local/wp-admin/

Для локального доступу необхідно додати доменні
імена до системного файлу hosts:

    127.0.0.1 dasha-honcharuk.local www.dasha-honcharuk.local

Через проблеми розпізнавання домену .local на Windows
під час експерименту також використовувалася команда
curl із параметром --resolve.

## SSL/TLS

Вебсервер налаштовано на автоматичне перенаправлення
з HTTP на HTTPS зі статусом 301 Moved Permanently.

Підтримуються протоколи TLS 1.2 та TLS 1.3.

Використовується самопідписний сертифікат із терміном
дії 365 днів. Браузер може повідомляти про відсутність
довіри до такого сертифіката.

Перевірку HTTPS проведено через curl із параметром
--cacert та відповідним публічним сертифікатом.

## Автоматизація SSL

На Ubuntu використовується Bash-скрипт та Cron.
Перевірка сертифіката виконується щодня о 03:00.

На Windows використовується PowerShell-скрипт та
Task Scheduler. Перевірка виконується щодня о 15:00.

Оновлення відбувається, якщо до завершення терміну
дії сертифіката залишилося не більше 30 днів.

Перед використанням скриптів в іншому середовищі
необхідно адаптувати абсолютні шляхи та ім'я користувача.
Для оновлення сертифіката Nginx має бути запущений.

## Збереження даних

Виконано експеримент із видаленням та повторним
створенням контейнерів:

    docker compose down
    docker compose up -d

Іменовані томи забезпечили збереження вмісту сайту
та бази даних після повторного запуску.

Не використовувати docker compose down -v,
якщо необхідно зберегти дані.

## Результати тестування

| Перевірка | Ubuntu | Windows |
|---|---|---|
| Розгортання контейнерів | Успішно | Успішно |
| Робота MySQL | Успішно | Успішно |
| HTTP redirect | 301 | 301 |
| HTTPS | 200 OK | 200 OK |
| Збереження даних | Успішно | Успішно |
| Оновлення SSL | Успішно | Успішно |
| Автоматизація | Cron | Task Scheduler |
| Мережева взаємодія | Успішно | Успішно |

Двостороннє тестування між Windows та Ubuntu
показало 0% втрат ICMP-пакетів після налаштування
правил брандмауера.

## Безпека

До репозиторію не додаються:

- Файли .env із реальними паролями
- Приватні SSL-ключі
- Сертифікати
- Журнали роботи
- Резервні копії баз даних
- XML-експорт із персональними даними

Репозиторій містить конфігурацію інфраструктури.
Вміст створеної сторінки BookSpace зберігається
в окремому локальному XML-експорті WordPress.

## Висновок

У результаті виконання роботи реалізовано розгортання
контейнеризованого вебзастосунку на Ubuntu та Windows.
Підтверджено переносимість конфігурацій Docker Compose,
працездатність HTTPS, збереження даних, автоматизацію
оновлення сертифікатів та двосторонню мережеву взаємодію.

BookSpace | 2026
