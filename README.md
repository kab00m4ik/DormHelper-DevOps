# Лабораторна робота №1: Аналіз, вимоги, життєвий цикл та архітектурне бачення

## DormHelper — Інформаційна система обліку та обробки заявок на технічне обслуговування і ремонт у студентському гуртожитку

## 1. Бізнес-ідея та функціональні вимоги (User Stories)

### Бізнес-ідея
У студентських гуртожитках процеси подання та опрацювання заявок на ремонт (сантехніка, електрика, опалення, меблі, замки, мережева інфраструктура в кімнатах і місцях загального користування) часто відбуваються через розрізнені чати, паперові журнали на вахті або усні звернення. Через це заявки губляться, пріоритети аварійних ситуацій визначаються із затримкою, студенти не бачать статусу виконання, а адміністрація й комендант не мають аналітики щодо типових поломок, термінів ремонту та завантаженості майстрів.

**DormHelper** — централізована веб- та мобільно-адаптивна інформаційна система для автоматизації життєвого циклу заявок на технічне обслуговування і ремонт у студентському гуртожитку. Система об'єднує **студентів (мешканців)**, **майстрів/технічний персонал**, **коменданта/адміністрацію гуртожитку** та **зовнішні сервіси сповіщень/автентифікації**, забезпечуючи прозорий трекінг статусів, пріоритизацію інцидентів, фотофіксацію проблем і звітності.

### Базовий набір функціональних вимог (User Stories)

| ID | Роль | Функціональна вимога (User Story) | Критерії приймання (Acceptance Criteria) | Пріоритет |
| :--- | :--- | :--- | :--- | :--- |
| **US-01** | Студент | Як мешканець гуртожитку, я хочу швидко створити заявку на поломку із зазначенням локації (корпус, блок/поверх, кімната або зона загального користування), категорії, опису та фото, щоб проблема була зафіксована. | Заявка отримує унікальний номер, статус `New`, зберігаються фото та метадані локації; обов'язкові поля валідуються. | Must Have |
| **US-02** | Студент | Як студент, я хочу переглядати історію своїх заявок і отримувати сповіщення при зміні статусу (призначення майстра, вихід на роботу, завершення, відхилення), щоб розуміти терміни вирішення. | Зміна статусу генерує подію та надсилає push/email/bot-сповіщення; у картці заявки відображається таймлайн змін. | Must Have |
| **US-03** | Студент | Як студент, я хочу оцінити якість виконаного ремонту та залишити коментар після закриття заявки, щоб адміністрація могла контролювати сервіс. | Оцінка (1–5) та коментар доступні для заявок у статусі `Resolved`; при низькій оцінці формується сигнал для перевірки комендантом. | Should Have |
| **US-04** | Комендант / Адміністратор | Як комендант/адміністратор, я хочу бачити єдиний реєстр заявок із фільтрацією за корпусом, статусом, категорією та пріоритетом (`Critical`, `High`, `Medium`, `Low`) і призначати виконавця, щоб оперативно реагувати на аварії. | Критичні заявки підсвічуються та піднімаються вгору списку; призначення майстра переводить заявку у `Assigned`. | Must Have |
| **US-05** | Майстер (Сантехнік / Електрик / Столяр) | Як майстер, я хочу бачити свій змінний/щоденний список призначених заявок, оновлювати їхні статуси (`In Progress`, `Blocked/Waiting Parts`, `Resolved`) та додавати фотозвіт/коментар про витрачені матеріали. | Майстер бачить лише призначені йому або відкриті у його спеціалізації заявки; перехід у `Resolved` вимагає коментаря або фотозвіту. | Must Have |
| **US-06** | Комендант / Адміністратор | Як керівник гуртожитку, я хочу формувати звіти за період щодо кількості заявок, середнього часу реакції (MTTR) та найчастіших поломок за блоками/категоріями, щоб планувати закупівлі та профілактику. | Звіт формується за обраний діапазон дат і підрозділ з можливістю експорту в CSV/PDF. | Could Have |
| **US-07** | Адміністратор системи | Як адміністратор, я хочу керувати ролями користувачів (RBAC), довідниками корпусів/кімнат/категорій робіт і розкладом змін майстрів, щоб система відповідала актуальній структурі гуртожитку. | Зміни ролей і прав застосовуються негайно з фіксацією в audit log; неавторизовані запити повертають `401/403`. | Must Have |

---

## 2. Нефункціональні вимоги (NFR) та їхній вплив на DevOps

Нефункціональні вимоги задають інженерні обмеження, які безпосередньо визначають вибір інфраструктури, пайплайнів CI/CD, засобів моніторингу та відмовостійкості:

| Категорія NFR | Цільовий показник / Вимога | Як це диктує інфраструктурні та DevOps-рішення |
| :--- | :--- | :--- |
| **Масштабованість (Scalability)** | Підтримка пікових сплесків звернень (заселення на початку семестру, опалювальний сезон, масові аварії водопостачання/електрики) — до 500–1 500 одночасних активних сесій і сплесків до 100+ заявок/хв без деградації API (`p95 < 300 мс` для читання/створення заявок). | Контейнеризація сервісів (Docker), горизонтальне масштабування stateless API та worker-нод за метриками CPU/RPS/черги (Kubernetes HPA або автоскейлінг хмарної платформи), винесення медіафайлів в об'єктне сховище (S3/MinIO) замість локального диска контейнера. |
| **Доступність (Availability)** | Цільовий SLA `99.5%`–`99.9%` у робочий час і під час аварійних подій; планові оновлення без зупинки обслуговування (zero-downtime deployments). | Rolling update / Blue-Green стратегії розгортання в CI/CD, health/readiness probes (`/health/live`, `/health/ready`), реплікація БД (Primary + Read Replica або керований кластер БД з автоматичним failover) та щоденні автоматичні бекапи з перевіркою відновлення. |
| **Безпека (Security)** | Захист персональних даних мешканців (ПІБ, кімната, контакти), розмежування доступу (RBAC: `Student`, `Technician`, `Commandant`, `Admin`), шифрування трафіку (`TLS 1.2/1.3`) і паролів/токенів, захист від OWASP Top 10 (SQLi, XSS, IDOR, брутфорс). | Секрети та ключі підписання токенів зберігаються у Secret Manager / CI/CD masked variables (не в Git), автоматичне SAST/SCA/container image сканування у CI pipeline (наприклад, Trivy / Semgrep), rate limiting на reverse proxy/API gateway, перевірка прав власності на рівні сервісів (захист від IDOR). |
| **Спостережливість (Observability)** | Повна прозорість стану системи: метрики продуктивності й черг, структуровані логи з `correlationId`/`traceId`, алертинг при помилках `5xx`, затримках обробки заявок або збоях розсилки сповіщень. | З першого комміту впроваджується структуроване логування (JSON з `traceId`), експорт метрик у форматі Prometheus (`/metrics`), збір трейсів (OpenTelemetry), дашборди в Grafana та правила сповіщень (Alertmanager/Telegram/Email) для чергової команди. |
| **Зручність супроводу та відтворюваність (Maintainability & IaC)** | Ідентичність середовищ `dev`, `staging`, `prod`; швидкий розворот і відкат релізу (MTTR відновлення після невдалого деплою `< 10 хв`). | Уся інфраструктура та конфігурації описуються як код (IaC / Docker Compose / Helm / Terraform), автоматизовані міграції БД у релізному пайплайні з можливістю відкату, обов'язкові unit/integration тести та smoke-перевірки перед перемиканням трафіку. |

---

## 3. Життєвий цикл та методологія

### Обрана методологія: Agile (Scrum) + DevOps
Для розробки **DormHelper** обрано ітеративно-інкрементальний підхід **Scrum** (спринти по 2 тижні) у тісній інтеграції з практиками **DevOps**. На відміну від каскадної моделі (Waterfall) або важкого класичного RUP із тривалими фазами Inception/Elaboration/Construction/Transition та ізоляцією команд розробки та експлуатації, Scrum + DevOps дозволяє кожні два тижні постачати працездатний інкремент продукту (наприклад, спочатку базову подачу заявки та рольовий доступ, далі — призначення майстра та сповіщення, згодом — аналітику та експорт звітів) і отримувати зворотний зв'язок від студентів і адміністрації гуртожитку.

### Як практики DevOps інтегруються в життєвий цикл розробки
1. **Планування та вимоги (Sprint Planning & Refinement):**
   - Разом із функціональними User Stories для кожної задачі визначаються NFR-критерії (час відповіді, логування, права доступу, міграції схеми).
   - Архітектурні рішення фіксуються у вигляді ADR через Pull Request до того, як почнеться масова реалізація модуля.
2. **Розробка та контроль версій (Code & Architecture as Code):**
   - Увесь код застосунку, діаграми (Mermaid/Structurizr), ADR, Dockerfiles та маніфести інфраструктури зберігаються в єдиному Git-репозиторії з гілкуванням `trunk-based` або короткими feature-гілками та обов'язковим Code Review.
3. **Безперервна інтеграція (CI):**
   - Кожен `push` або `Pull Request` автоматично запускає збірку, лінтери/статичний аналіз, unit- та інтеграційні тести, перевірку вразливостей залежностей і збірку версійованого Docker-образу.
   - Мердж у головну гілку можливий лише після успішного проходження всіх перевірок CI.
4. **Безперервна доставка / розгортання (CD):**
   - Після успішної CI-збірки пайплайн автоматично розгортає оновлення на `staging`, проганяє smoke/API-тести та (за правилами релізу) виконує безперервне або кероване розгортання на `production` з автоматичною перевіркою health-checks і швидким відкатом у разі збою.
5. **Експлуатація, моніторинг і зворотний зв'язок (Operate & Monitor):**
   - Метрики (затримки HTTP, кількість помилок, глибина черги сповіщень, час закриття заявок) і логи надходять у систему моніторингу.
   - Під час **Sprint Review** та **Retrospective** команда аналізує як відгуки користувачів гуртожитку, так і технічні метрики (кількість інцидентів, час відновлення, вузькі місця), перетворюючи їх на задачі наступного спринту.

---

## 4. Архітектурне проєктування (C4 та модель 4+1)

> Примітка: Діаграми нижче описані за допомогою Mermaid.js відповідно до підходу *Architecture as Code (AaC)*. Текстова модель C4 у форматі Structurizr DSL також збережена у файлі [architecture.dsl](architecture.dsl).

### 4.1 C4 Рівень 1: System Context
Діаграма показує систему **DormHelper** у центрі, її користувачів (студентів, майстрів, коменданта/адміністрацію, системного адміністратора) та зовнішні сервіси (провайдер автентифікації/SSO або поштовий/месенджер-шлюз сповіщень, об'єктне сховище фото).

```mermaid
flowchart TB
    subgraph Users["Користувачі системи"]
        Student["Студент (Мешканець)<br/><i>Подає заявки, стежить за статусом, оцінює ремонт</i>"]
        Tech["Майстер / Техперсонал<br/><i>Опрацьовує заявки, оновлює статус, додає фотозвіт</i>"]
        Cmd["Комендант / Адміністрація<br/><i>Керує пріоритетами, призначає майстрів, дивиться звіти</i>"]
        SysAdmin["Системний адміністратор<br/><i>Керує ролями, довідниками корпусів/кімнат і налаштуваннями</i>"]
    end

    DormHelper["<b>DormHelper System</b><br/><i>[Software System]</i><br/>Інформаційна система обліку та обробки заявок на ТО і ремонт у гуртожитку"]

    AuthProvider["Зовнішній Identity / SSO Provider<br/><i>[External System]</i><br/>Університетський SSO / OAuth2 / SMTP"]
    NotifyGateway["Шлюз сповіщень (Email / Telegram / Push)<br/><i>[External System]</i><br/>Доставка повідомлень про зміни статусів та аварії"]
    ObjectStorage["Об'єктне сховище медіа (S3 / MinIO)<br/><i>[External System]</i><br/>Зберігання фото поломок та фотозвітів"]

    Student -->|"HTTPS (Web / Mobile UI)<br/>Створює заявки, переглядає статус"| DormHelper
    Tech -->|"HTTPS (Web / Mobile UI)<br/>Оновлює статус та фотозвіт"| DormHelper
    Cmd -->|"HTTPS (Web UI)<br/>Призначає виконавців, формує звіти"| DormHelper
    SysAdmin -->|"HTTPS (Admin UI)<br/>Налаштовує довідники та RBAC"| DormHelper

    DormHelper -->|"OIDC / OAuth2 / SMTP<br/>Автентифікація та поштові сповіщення"| AuthProvider
    DormHelper -->|"HTTPS / Bot API / Push API<br/>Надсилає сповіщення користувачам"| NotifyGateway
    DormHelper -->|"HTTPS (S3 API / Presigned URLs)<br/>Зберігає та віддає фотографії"| ObjectStorage
```

---

### 4.2 C4 Рівень 2: Container
Діаграма розкриває внутрішню структуру DormHelper на рівні виконуваних контейнерів (веб-клієнт, API/модульний моноліт, фоновий воркер сповіщень та звітів, реляційна БД, кеш/брокер подій) і їхню взаємодію.

```mermaid
flowchart TB
    User(["<b>Студент / Майстер / Комендант</b><br/>[Person]"])

    subgraph DormHelper_Boundary ["Межі системи DormHelper"]
        SPA["<b>Single-Page Application</b><br/>[Container: React / TypeScript]<br/>Інтерфейс подання заявок, реєстру звернень, кабінету майстра та аналітики"]
        API["<b>Core Backend API</b><br/>[Container: ASP.NET Core / C#]<br/>Обробляє бізнес-логіку заявок, ролі (RBAC), валідацію, історію статусів та Outbox"]
        Worker["<b>Notification & Report Worker</b><br/>[Container: Background Worker]<br/>Асинхронно обробляє події зміни статусів, надсилає сповіщення та формує звіти"]

        DB[("<b>Relational Database</b><br/>[Container: PostgreSQL]<br/>Зберігає заявки, історію змін, користувачів, кімнати/корпуси та outbox-події")]
        Cache[("<b>In-Memory Cache & Queue</b><br/>[Container: Redis]<br/>Кешує довідники приміщень/категорій, лімітує запити та тримає чергу задач")]
        S3[("<b>Object Storage</b><br/>[Container: MinIO / S3]<br/>Зберігає фотографії поломок та фотозвіти виконаних робіт")]
    end

    UniSSO["<b>Університетський SSO / Auth</b><br/>[External System]"]
    NotifySys["<b>Telegram API / SMTP</b><br/>[External System]"]

    %% Взаємодія
    User -->|"Відкриває портал та керує заявками (HTTPS)"| SPA
    SPA -->|"Викликає REST API (JSON / HTTPS)"| API
    SPA -->|"Завантажує та переглядає фото за Pre-signed URLs (HTTPS)"| S3

    API -->|"Читає та записує дані заявок і Outbox (TCP / SQL)"| DB
    API -->|"Кешує довідники та ставить задачі в чергу (TCP)"| Cache
    API -->|"Генерує Pre-signed URLs для фото (S3 API)"| S3
    API -->|"Перевіряє токени авторизації (HTTPS)"| UniSSO

    Worker -->|"Бере задачі на відправку сповіщень та звіти (TCP)"| Cache
    Worker -->|"Читає дані заявок та оновлює статус доставки (TCP / SQL)"| DB
    Worker -->|"Надсилає сповіщення користувачам (HTTPS / SMTP)"| NotifySys

    classDef person fill:#08427b,stroke:#052e56,color:#ffffff
    classDef container fill:#438dd5,stroke:#2e6295,color:#ffffff
    classDef db fill:#2b6cb0,stroke:#1a365d,color:#ffffff
    classDef external fill:#999999,stroke:#6b6b6b,color:#ffffff

    class User person
    class SPA,API,Worker container
    class DB,Cache,S3 db
    class UniSSO,NotifySys external
```

---

### 4.3. Модель 4+1: Фізичний вигляд / Вигляд розгортання (Deployment View)
Показує, як програмні контейнери DormHelper мапляться на інфраструктуру та кластер Kubernetes з урахуванням масштабованості, безпеки та observability.

```mermaid
flowchart TB
    subgraph Client_Node ["Клієнтське середовище"]
        Browser["Браузер або мобільний пристрій"]
    end

    subgraph Cloud_Infra ["Хмарна інфраструктура"]
        LB["Reverse Proxy / Ingress - TLS, Rate Limiting"]

        subgraph K8s_Cluster ["Kubernetes Cluster - Production"]
            subgraph App_Namespace ["Namespace: dormhelper-prod"]
                Frontend_Pods["Deployment: Frontend SPA - Nginx + React, Replicas: 2"]
                API_Pods["Deployment: Core Backend API - ASP.NET Core, HPA: 2..8"]
                Worker_Pods["Deployment: Notification Worker - HPA: 1..4"]
                Redis_Pod["StatefulSet: Redis - Cache and Queue"]
            end

            subgraph Monitoring_Namespace ["Namespace: observability"]
                Prom_Grafana["Prometheus + Grafana + Loki"]
            end
        end

        subgraph Managed_Services ["Сховища даних та медіа"]
            PG_Cluster[("PostgreSQL Cluster - Primary + Replica")]
            S3_Bucket[("Object Storage S3 / MinIO - Фото та звіти")]
        end
    end

    Browser -->|"HTTPS 443"| LB
    Browser -->|"HTTPS Pre-signed URL"| S3_Bucket
    LB -->|"HTTP 80"| Frontend_Pods
    LB -->|"HTTP 8080 /api/*"| API_Pods

    API_Pods -->|"TCP 5432"| PG_Cluster
    API_Pods -->|"TCP 6379"| Redis_Pod
    API_Pods -->|"HTTPS S3 API"| S3_Bucket

    Worker_Pods -->|"TCP 6379"| Redis_Pod
    Worker_Pods -->|"TCP 5432"| PG_Cluster
    Worker_Pods -->|"HTTPS S3 API"| S3_Bucket

    Prom_Grafana -.->|"Scrape metrics and logs"| API_Pods
    Prom_Grafana -.->|"Scrape metrics and logs"| Worker_Pods

    classDef k8s fill:#326ce5,stroke:#1e40af,color:#ffffff
    classDef storage fill:#0f766e,stroke:#115e59,color:#ffffff
    classDef obs fill:#7c3aed,stroke:#5b21b6,color:#ffffff

    class Frontend_Pods,API_Pods,Worker_Pods,Redis_Pod k8s
    class PG_Cluster,S3_Bucket storage
    class Prom_Grafana obs
```

---

## 5. Журнал архітектурних рішень (Architecture Decision Records)

Усі архітектурні рішення зберігаються у каталозі docs/adr/:
1. [ADR-0001: Гібридна архітектура зберігання даних (PostgreSQL + S3 Object Storage)](docs/adr/adr_0001.md)
2. [ADR-0002: Вибір технологічного стеку та асинхронної обробки задач у Kubernetes](docs/adr/adr_0002.md)

---

# Лабораторна робота №2: Контейнеризація та локальне середовище

## DormHelper — Інформаційна система обліку та обробки заявок на технічне обслуговування і ремонт у студентському гуртожитку

---

## 1. Підготовка кодової бази та дотримання 12-Factor App

### Відповідність сервісів діаграмі C4 Container
У локальному середовищі розгортаються ключові контейнери архітектури **DormHelper**:
- **Frontend SPA (`frontend`)** — веб-інтерфейс для студентів, майстрів, коменданта та адміністратора (React/TypeScript збірка, віддається через Nginx).
- **Core Backend API (`backend`)** — сервіс бізнес-логіки заявок, ролей (RBAC), історії статусів та публікації подій (`ASP.NET Core / C#`).
- **PostgreSQL (`db`)** — реляційна база даних заявок, користувачів, локацій гуртожитку та записів Outbox.
- **Redis (`cache`)** — кеш довідників, rate limiting та черга фонових задач.
- **MinIO (`minio`)** — локальне S3-сумісне об'єктне сховище для фотографій поломок і фотозвітів.

### Дотримання принципів 12-Factor App
- **Фактор III (Конфігурація / Config):** порти, імена баз даних, користувачі, паролі та ключі підписання не зашиті жорстко в коді й передаються через змінні оточення (`environment` / `.env`, шаблон у [.env.example](.env.example)).
- **Фактор VI (Процеси / Processes):** контейнери `frontend` та `backend` працюють як безстанові (stateless) процеси; усі дані стану зберігаються у `PostgreSQL`, `Redis`, `MinIO` або у винесених Docker `volumes`.
- **Фактор IX (Утилізованість / Disposability):** сервіси мають налаштовані `healthcheck` та запускаються з коректною обробкою завершення процесів (`SIGTERM`).

---

## 2. Dockerfile, Multi-stage builds, .dockerignore та Non-Root користувачі

Для кожного власного сервісу підготовлено багатоетапний `Dockerfile` (`builder` -> `runtime`) та файл виключень `.dockerignore`:

- **Frontend:** [frontend/Dockerfile](frontend/Dockerfile) та [frontend/.dockerignore](frontend/.dockerignore). На першому етапі (`node:22-alpine`) збирається статика застосунку, на другому (`nginxinc/nginx-unprivileged:1.27-alpine`) копіюється лише готовий бандл `dist`, а процес працює від непривілейованого користувача `nginx` (`UID 101`) на порту `8080`.
- **Backend:** [backend/Dockerfile](backend/Dockerfile) та [backend/.dockerignore](backend/.dockerignore). На етапі збірки (`mcr.microsoft.com/dotnet/sdk:8.0-alpine`) виконується `dotnet restore` і `dotnet publish`, а у фінальний образ (`mcr.microsoft.com/dotnet/aspnet:8.0-alpine`) переноситься лише скомпільований застосунок із запуском від користувача `appuser` (`UID 10001`).

---

## 3. Оркестрація локального середовища (Docker Compose)

Конфігурація описана у файлі [docker-compose.yml](docker-compose.yml).

### Мережева ізоляція (`Networks`)
- **`frontend-net`:** з'єднує `frontend` та `backend` (щоб фронтенд міг проксіювати/звертатися до API).
- **`backend-net`:** внутрішня мережа для `backend`, `db`, `cache` та `minio`. База даних `db` підключена **лише** до `backend-net` — вона недоступна з `frontend-net` і не прокидає порт назовні (`ports` не задано).

### Постійні сховища (`Volumes`)
- `pg_data` — зберігає дані `PostgreSQL` між перезапусками та перестворенням контейнерів.
- `redis_data` — зберігає дані кешу/черги `Redis`.
- `minio_data` — зберігає завантажені фотографії заявок і звітів у `MinIO`.

### Перевірки стану та порядок запуску (`Healthchecks` + `depends_on`)
- Для `db`, `cache`, `minio` та `backend` налаштовано секції `healthcheck`.
- Залежні сервіси використовують `depends_on` з умовою `condition: service_healthy`, щоб `backend` стартував лише після готовності `db`, `cache` і `minio`, а `frontend` — після проходження healthcheck у `backend`.

---

## 4. Оновлення архітектурної документації (ADR)

Додано запис [ADR-0003: Вибір Alpine-образів, non-root користувачів та ізольованих мереж у Docker Compose](docs/adr/adr_0003.md).

---

# Лабораторна робота №3: Безперервна інтеграція (CI) та контроль якості коду

Мета: автоматизувати перевірку якості й безпеки коду (Quality Gates), налаштувати CI-конвеєр у GitHub Actions та організувати публікацію незмінних Docker-образів системи **DormHelper** у реєстр контейнерів GHCR.

## Стратегія розгалуження та захист main

- Модель: GitHub Flow — основна гілка `main` завжди залишається стабільною, а всі зміни виконуються у короткоживучих гілках (`feat/*`, `fix/*`, `docs/*`, патч-гілках) і вливаються через Pull Request.
- **Branch Protection Rules для `main`:**
  - Зміни до `main` вносяться через Pull Request із проходженням обов'язкових перевірок.
  - Обов'язкове успішне проходження всіх 5 перевірок CI (*Status Checks*): `Lint Code & Dockerfiles`, `Run Tests & Verify Builds`, `Security Scan (Dependencies & Configs)`, `Build, Scan & Push (backend)`, `Build, Scan & Push (frontend)`.

## Структура CI-пайплайну (`.github/workflows/ci.yml`)

| Етап (Stage) | Джоба (Job) | Інструменти та перевірки | Принцип Fail Fast |
| :--- | :--- | :--- | :--- |
| 1. Linting | Lint Code & Dockerfiles | Перевірка наявності ключових файлів проєкту, Hadolint (`hadolint/hadolint` із `--failure-threshold error` для `frontend/Dockerfile` та `backend/Dockerfile`) | Помилка структури або критична помилка `Dockerfile` зупиняє конвеєр |
| 2. Testing | Run Tests & Verify Builds | Модульні тести `unittest` (валідація заявок та переходів статусів), перевірка `frontend/index.html` | Падіння будь-якого тесту блокує збірку образів |
| 3. DevSecOps (SCA) | Security Scan (Dependencies & Configs) | Trivy (`aquasecurity/trivy-action`, `fs`-сканування репозиторію за рівнями `CRITICAL,HIGH`) | Наявність вразливостей `CRITICAL` або `HIGH` завершує етап з помилкою |
| 4. Build & Package | Build, Scan & Push (backend / frontend) | Docker Buildx, локальний тег `ci-scan`, сканування зібраного образу через Trivy (`CRITICAL`, `ignore-unfixed: true`), тегування `sha-<GIT_SHA>` / SemVer, публікація в GHCR | Сканування виконується до пушу, а публікація в GHCR — на подію `push` (`main` / теги `v*.*.*`) |

## Артефакти та документація

- Реєстр контейнерів (GHCR):
  - `ghcr.io/kab00m4ik/dormhelper-backend:sha-<7-символів-коміту>`
  - `ghcr.io/kab00m4ik/dormhelper-frontend:sha-<7-символів-коміту>`
- Локальна перевірка середовища та образів:
  ```bash
  docker compose config
  docker compose up -d --build
  
- Архітектурне рішення: [ADR-0004: CI/CD Pipeline, DevSecOps Scanning, and GHCR Publishing for DormHelper](docs/adr/adr_0004.md)

---

# Лабораторна робота №4: Інфраструктура та автоматизація (IaC: Terraform + Ansible)

Мета: реалізувати декларативне описування інфраструктури за допомогою Terraform, автоматизувати конфігурацію середовища застосунку **DormHelper** через Ansible та зафіксувати результати перевірки й архітектурні рішення у репозиторії `kab00m4ik/DormHelper-DevOps`[cite: 6, 8, 9].

## Стратегія розгалуження та адаптація середовища

- Модель роботи: зміни розробляються у цільовій гілці (`feat/lab4-iac-terraform-ansible`), проходять локальну перевірку та інтегруються до `main` через Pull Request[cite: 5, 7, 9].
- **Локальний fallback-сценарій (WSL2 / Ubuntu):** через відсутність активної хмарної підписки Azure та обмеження доступу до ресурсів хмарне розгортання ВМ адаптовано до відтворюваного локального контуру (`localhost`) із провайдерами `local` і `null`[cite: 5, 6].

## Структура інфраструктури та автоматизації

| Компонент | Шлях у репозиторії | Ключові файли та ресурси | Призначення |
| :--- | :--- | :--- | :--- |
| Terraform (IaC) | `terraform/` | `provider.tf`, `variables.tf`, `main.tf`, `outputs.tf`, `.gitignore`, `.terraform.lock.hcl`[cite: 1] | Провайдери `local` і `null`, генерація конфігураційних файлів/інвентарю та локальна перевірка через `local-exec` |
| Ansible (CM) | `ansible/` | `inventory.ini`, `group_vars/all.yml`, `playbook.yml`, `roles/common/tasks/main.yml`[cite: 1] | Ідемпотентна конфігурація `localhost` (`ansible_connection=local`), створення каталогів та рендеринг конфігурації |
| Документація (ADR) | `docs/adr/` | `adr_0004.md` | Фіксація архітектурного рішення, локального сценарію та розподілу відповідальності між Terraform і Ansible |

## Артефакти та швидкий запуск

- Репозиторій та гілки:
  - Репозиторій: `kab00m4ik/DormHelper-DevOps`[cite: 6]
  - Робоча гілка та основна гілка: `feat/lab4-iac-terraform-ansible` -> `main`[cite: 7]
- Локальна перевірка Terraform та Ansible:
  ```bash
  cd terraform
  terraform init
  terraform validate
  terraform plan
  terraform apply

  cd ../ansible
  ansible-playbook --syntax-check playbook.yml
  ansible -i inventory.ini all -m ping
  ansible-playbook -i inventory.ini playbook.yml
  ```
  - Архітектурне рішення: [ADR-0005: Infrastructure as Code (Terraform) and Configuration Management (Ansible) for DormHelper](docs/adr/adr_0005.md)
