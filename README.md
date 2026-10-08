**Nombre:** Axel Gomez Moreno

## Proyecto

### Rent a Friend

Rent a Friend es una plataforma para contratar por horas a un acompañante platónico para ir de compras, a una boda, a un evento o para practicar un idioma.

Para este prototipo escogimos se eligio un alcance pequeño , el usuario es un **cliente** y puede:

- **Registrarse e iniciar sesión:** crea una cuenta con correo, contraseña y nombre completo. Al iniciar sesión recibe un token JWT que la app usa en las demás peticiones.
- **Listar acompañantes y filtrar por tipo de servicio:** ve los acompañantes con su ciudad, idiomas, servicios y tarifa por hora. Puede filtrar por Compras, Bodas, Eventos o Práctica de idiomas.
- **Crear una reserva:** escoge un acompañante, el tipo de servicio, la fecha, la hora y el número de horas. La reserva queda en estado `pending`.
- **Dejar una reseña:** desde *Mis reservas* califica a un acompañante de 1 a 5 con un comentario opcional. La reseña aparece en el detalle del acompañante.

### Limitaciones del prototipo

- El token JWT se guarda solo en memoria: al cerrar la app hay que iniciar sesión otra vez.
- Los acompañantes son datos de prueba (3 en MongoDB y 3 usuarios con rol `companion` en PostgreSQL); no se pueden registrar ni iniciar sesión desde la app.
- No hay verificación de correo ni recuperación de contraseña.
- Profiles no consulta a Core, así que no comprueba que la reserva de una reseña exista ni que sea del usuario.
- Como es solo para desarrollo, la comunicación es HTTP sin cifrar y el CORS acepta cualquier origen.

## Arquitectura

### Vista de Componentes y Conectores (C&C)

```mermaid
flowchart TB
    APP["#lt;#lt;ui (clients)#gt;#gt;<br/><b>Flutter app</b><br/>Dart / Flutter<br/>(móvil y web)"]

    subgraph DC["Docker Compose"]
        direction TB
        NGINX["#lt;#lt;service#gt;#gt;<br/><b>Nginx</b><br/>nginx:alpine<br/>sirve el build web de Flutter"]
        CORE["#lt;#lt;service#gt;#gt;<br/><b>Core service</b><br/>Go, REST"]
        PROF["#lt;#lt;service#gt;#gt;<br/><b>Profiles service</b><br/>Go, GraphQL"]
        PG[("#lt;#lt;RDBMS#gt;#gt;<br/><b>PostgreSQL</b><br/>postgres:16 · users, bookings")]
        MG[("#lt;#lt;NoSQL#gt;#gt;<br/><b>MongoDB</b><br/>mongo:7 · companions, reviews")]
    end

    APP -- "#lt;#lt;http#gt;#gt;: 8080<br/>REST / JSON" --> CORE
    APP -- "#lt;#lt;http#gt;#gt;: 8081<br/>GraphQL" --> PROF
    APP -. "#lt;#lt;http#gt;#gt;: 3000<br/>descarga del build web" .-> NGINX
    CORE -- "#lt;#lt;DB conn#gt;#gt;: 5432" --> PG
    PROF -- "#lt;#lt;DB conn#gt;#gt;: 27017" --> MG
```

#### Puertos


| Componente | Puerto interno | Puerto publicado | Protocolo | Quién se conecta |
|---|---|---|---|---|
| Flutter app | — (solo cliente) | — | HTTP | Es quien se conecta a Core (8080), Profiles (8081) y Nginx (3000) |
| Core service | 8080 | 8080 | HTTP (REST/JSON) | Flutter app |
| Profiles service | 8081 | 8081 | HTTP (GraphQL en `POST /graphql`) | Flutter app |
| Nginx (`frontend`) | 80 | 3000 | HTTP | Navegador con la app web |
| PostgreSQL | 5432 | 5432 | Protocolo de PostgreSQL | Core service (dentro de la red de Docker) |
| MongoDB | 27017 | 27018 | Protocolo de MongoDB | Profiles service (dentro de la red de Docker) |



### Estilos de arquitectura usados

- **Cliente-servidor:** El cliente desde la app Flutter  pide los datos a los servicios por HTTP. Los servicios no inician comunicación con la app.
- **Basado en servicios :** la lógica está en dos servicios Go independientes, cada uno con su propia base de datos y su propio contenedor. Core maneja usuarios y reservas en PostgreSQL; Profiles maneja acompañantes y reseñas en MongoDB. 
- **Arquitectura por capas dentro de cada servicio:** `handler -> service -> domain <- repository`. El handler no accede a la base de datos y el dominio no depende de ninguna tecnología.


#### Componentes

| Componente | Estereotipo | Categoría | Estado | Tecnología | Puertos (provided / required) 
|---|---|---|---|---|---|
| Flutter app | `<<ui (clients)>>` | Computacional | Stateless | Dart, Flutter (Material 3, `provider`, `http`) | `clientPort` required → Core (8080), Profiles (8081) y Nginx (3000) | 
| Nginx (`frontend`) | `<<service>>` | Computacional | Stateless | `nginx:alpine` con el build web de Flutter | `clientPort` provided (80, publicado 3000) | 
| Core service | `<<service>>` | Computacional | Stateless | Go, `net/http`, pgx, JWT, bcrypt, goose | `clientPort` provided (8080); `databasePort` required → PostgreSQL (5432) | 
| Profiles service | `<<service>>` | Computacional | Stateless | Go, graphql-go, driver oficial de MongoDB | `clientPort` provided (8081); `databasePort` required → MongoDB (27017) | 
| PostgreSQL | `<<RDBMS>>` | Almacén de datos | Stateful | PostgreSQL 16 (`postgres:16-alpine`) | `servicePort` provided (5432) | 
| MongoDB | `<<NoSQL>>` | Almacén de datos | Stateful | MongoDB 7 (`mongo:7`) | `servicePort` provided (27017) | 

- **Flutter app:** es un único componente cliente con una sola base de código. Corre como app móvil (Android) o como app web en el navegador. Guarda el token en memoria y se conecta a los dos servicios. Tiene capas `config`, `domain`, `data` (`CoreApiClient` y `ProfilesApiClient`), `state` y `ui`.
- **Nginx:** corre en el contenedor `frontend`. Es un Dockerfile de dos etapas: compila la app con `flutter build web --release` y copia el resultado a `nginx:alpine`. Las URLs de los servicios se fijan al compilar (`CORE_URL` y `PROFILES_URL`).
- **Core service:** registro, inicio de sesión (JWT HS256, 24 h) y reservas. Crea el esquema al arrancar con migraciones goose.
- **Profiles service:** lista acompañantes (con filtro por servicio), lista reseñas y crea reseñas, con rating de 1 a 5.
- **PostgreSQL:** tablas `users` y `bookings`. Tiene relaciones y restricciones (clave foránea, `CHECK` de rol y de estado).
- **MongoDB:** colecciones `companions` y `reviews`. Cada acompañante trae sus idiomas y servicios como listas dentro del mismo documento.

#### Conectores

| Conector | Roles (client → server) | Estereotipo | Grupo (06) | Puerto | Interacción |
|---|---|---|---|---|---|
| REST | Flutter app → Core service | `<<http>>` | Direct Call | 8080 | Síncrona, petición/respuesta, JSON |
| GraphQL | Flutter app → Profiles service | `<<http>>` | Direct Call | 8081 | Síncrona, petición/respuesta, `POST /graphql` | 
| Descarga del build web | Flutter app (navegador) → Nginx | `<<http>>` | Direct Call | 3000 (→ 80) | Síncrona, archivos estáticos | 
| Conexión a PostgreSQL | Core service → PostgreSQL | `<<DB Connection>>` (`<<DB conn>>` en el diagrama) | Data Access | 5432 | Síncrona, protocolo de PostgreSQL | 
| Conexión a MongoDB | Profiles service → MongoDB | `<<DB Connection>>` (`<<DB conn>>` en el diagrama) | Data Access | 27017 | Síncrona, protocolo de MongoDB | 

R

### Relaciones

- La **Flutter app** usa **Core service** (REST) para registro, inicio de sesión y reservas, y usa **Profiles service** (GraphQL) para listar acompañantes y manejar reseñas.
- **Core service** es el único que accede a **PostgreSQL** y **Profiles service** es el único que accede a **MongoDB**.
- Core y Profiles no se comunican entre sí. Comparten el secreto `JWT_SECRET`: Core firma el token al iniciar sesión y ambos lo validan con el mismo secreto. El identificador del usuario (`sub`) sirve como `client_id` en las reservas y en las reseñas.
- Los acompañantes tienen el mismo identificador en los dos lados: `users.id` en PostgreSQL (rol `companion`) y `companions.user_id` en MongoDB.

Ejemplo del flujo para crear una reserva:

1. La app envía `POST /auth/login` a Core y recibe el token.
2. La app pide a Profiles `companions(service: "shopping")` con `Authorization: Bearer <token>` y muestra la lista.
3. El usuario escoge un acompañante y confirma. La app envía `POST /bookings` a Core.
4. Core valida el token, comprueba que el acompañante exista con rol `companion` y guarda la reserva en PostgreSQL con estado `pending`.
5. En *Mis reservas*, el usuario deja una reseña. La app envía la mutación `createReview` a Profiles, que la guarda en MongoDB.


## Como se ejecuta

### Despliegue local

**Requisitos:** [Docker Desktop](https://www.docker.com/products/docker-desktop/) . Para ejecutar la app en un celular Android también hacen falta el SDK de Flutter, `adb` (Android platform-tools) y un celular con la depuración USB activada.

Los comandos son para PowerShell, desde la raiz del proyecto 

1. Crear el archivo de variables de entorno y editar los valores si se quiere:

   ```powershell
   Copy-Item .env.example .env
   ```

   Este define `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` y `JWT_SECRET`.

2. Construir y levantar todos los contenedores:

   ```powershell
   docker compose up --build
   ```


3. Comprobar que los servicios responden:

   ```powershell
   curl.exe localhost:8080/health
   curl.exe localhost:8081/health
   ```

4. Abrir la app web en el navegador: **http://localhost:3000**

| URL | Qué es |
|---|---|
| http://localhost:3000 | App web (Nginx) |
| http://localhost:8080 | Core service (REST) |
| http://localhost:8081/graphql | Profiles service (GraphQL, requiere token) |



### App móvil (Android)

Con los contenedores arriba:

**Celular físico por USB.** El celular no ve el `localhost` del computador, así que se redirigen los puertos con `adb reverse` y se pasan las URLs con `--dart-define`:

```powershell
adb devices
adb reverse tcp:8080 tcp:8080
adb reverse tcp:8081 tcp:8081
cd mobile
flutter run --dart-define=CORE_URL=http://localhost:8080 --dart-define=PROFILES_URL=http://localhost:8081
```

**Emulador de Android.** Las URLs por defecto (`http://10.0.2.2:8080` y `http://10.0.2.2:8081`) ya apuntan al computador anfitrión:

```powershell
cd mobile
flutter run
```

### Ejemplos de uso de las APIs

REST (Core):

```powershell
curl.exe -X POST localhost:8080/auth/login -H "Content-Type: application/json" -d "{\"email\":\"[CORREO]\",\"password\":\"[CONTRASEÑA]\"}"
```

| Método | Ruta | Auth | Descripción |
|---|---|---|---|
| GET | `/health` | No | Verifica que el servicio esté vivo |
| POST | `/auth/register` | No | Crea un usuario con rol `client` |
| POST | `/auth/login` | No | Devuelve el token JWT |
| POST | `/bookings` | Bearer JWT | Crea una reserva |
| GET | `/bookings` | Bearer JWT | Lista las reservas del usuario autenticado |

GraphQL (Profiles, `POST /graphql` con Bearer JWT):

```graphql
type Query {
  companions(service: String): [Companion!]!
  reviews(companionId: Int!): [Review!]!
}

type Mutation {
  createReview(bookingId: Int!, companionId: Int!, rating: Int!, comment: String): Review!
}
```

### Estructura del proyecto

```
.
├── docker-compose.yml
├── .env.example
├── db/
│   └── mongo/init.js            # acompañantes de prueba y los índices de MongoDB
├── services/
│   ├── core/                    # Go, REST, PostgreSQL (migraciones en internal/repository/postgres/migrations)
│   └── profiles/                # Go, GraphQL, MongoDB
└── mobile/                      # Flutter (Dart) + Dockerfile del build web con Nginx
```
