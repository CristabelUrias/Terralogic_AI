# TerraLogic AI 🌱🤖

Sistema inteligente de análisis agrícola basado en Inteligencia Artificial para monitoreo de cultivos, análisis NDVI, generación de alertas automáticas y gestión agrícola utilizando FastAPI, React, PostgreSQL, Docker y Kubernetes.

---

# 🚀 Tecnologías Utilizadas

## Frontend
- React
- TypeScript
- Vite
- Axios

## Backend
- FastAPI
- SQLAlchemy
- JWT Authentication
- SlowAPI (Rate Limiting)

## Base de Datos
- PostgreSQL 17

## DevOps
- Docker
- Docker Compose
- Kubernetes

## Inteligencia Artificial
- Gemini AI

---

# 📁 Estructura del Proyecto

```txt
terralogic/
│
├── backend/
├── FRONTEND/
├── k8s/
├── schema.sql
├── docker-compose.yml
└── README.md
```

---

# ⚙️ Requisitos

Antes de comenzar instalar:

- Docker Desktop
- Kubernetes habilitado en Docker Desktop
- kubectl
- Git

---

# 🔧 Habilitar Kubernetes en Docker Desktop

Abrir:

```txt
Docker Desktop → Settings → Kubernetes
```

Activar:

```txt
Enable Kubernetes
```

Esperar a que Docker Desktop inicialice Kubernetes.

---

# ✅ Verificar Kubernetes

```bash
kubectl get nodes
```

Debe aparecer algo similar a:

```txt
docker-desktop   Ready
```

---

# 📥 Clonar Proyecto

```bash
git clone https://github.com/TU_USUARIO/TerraLogic-AI.git

cd TerraLogic-AI
```

---

# 🔐 Variables de Entorno

Crear archivo:

```txt
backend/.env
```

Contenido:

```env
APP_NAME=TerraLogic AI
DEBUG=true

# DATABASE CONFIGURATION
DATABASE_URL=postgresql://postgres:05072001@host.docker.internal:5432/terralogic

# JWT CONFIGURATION
JWT_SECRET_KEY=terra_logic_3e94bb706b4c165eba0e589f0c7748ee28b0c673
JWT_ALGORITHM=HS256
JWT_ACCESS_TOKEN_EXPIRE_MINUTES=60

# CORS CONFIGURATION
ALLOWED_ORIGINS=http://localhost:3000
UPLOAD_DIR=./uploads

# API DE GEMINI Y CREDENCIALES DE TERRALOGIC GMAIL
GEMINI_API_KEY=TU_API_KEY
GMAIL_USER=TerraLogicSV@gmail.com
GMAIL_PASSWORD=yefyeosdtswbvrbn

```

---

# 🐳 Ejecutar con Docker Compose

## Construir y levantar contenedores

```bash
docker compose up --build
```

---

# 🌐 Acceso Local Docker

## Frontend

```txt
http://localhost:3000
```

## Backend

```txt
http://localhost:8000
```

---

# ☸️ Despliegue Kubernetes

# 🏗️ Construir Imágenes Docker

## Backend

```bash
docker build -t terralogic-backend ./backend
```

## Frontend

```bash
docker build -t terralogic-frontend ./FRONTEND
```

---

# 🚀 Aplicar Recursos Kubernetes

Desde carpeta:

```txt
k8s/
```

Ejecutar:

```bash
kubectl apply -f .
```

---

# ✅ Verificar Pods

```bash
kubectl get pods
```

Todos los pods deben aparecer en estado:

```txt
Running
```

---

# ✅ Verificar Services

```bash
kubectl get services
```

---

# 🗄️ Inicializar Base de Datos

IMPORTANTE:

El proyecto requiere importar manualmente el archivo `schema.sql` en PostgreSQL.

---

# 📤 Copiar schema.sql al Pod PostgreSQL

```bash
kubectl cp schema.sql NOMBRE_DEL_POD_POSTGRES:/schema.sql
```

Ejemplo:

```bash
kubectl cp schema.sql postgres-6846f67986-7hrbq:/schema.sql
```

---

# ▶️ Ejecutar schema.sql

```bash
kubectl exec -it NOMBRE_DEL_POD_POSTGRES -- psql -U terralogic -d terralogic -f /schema.sql
```

Ejemplo:

```bash
kubectl exec -it postgres-6846f67986-7hrbq -- psql -U terralogic -d terralogic -f /schema.sql
```

---

# 🔄 Reiniciar Backend

```bash
kubectl rollout restart deployment backend
```

---

# 🔌 Port Forwarding

Docker Desktop Kubernetes en Windows puede requerir port-forward manual.

## Frontend

```bash
kubectl port-forward service/frontend-service 3000:3000
```

## Backend

```bash
kubectl port-forward service/backend-service 8000:8000
```

---

# 🌍 Acceso Local Kubernetes

## Frontend

```txt
http://localhost:3000
```

## Backend

```txt
http://localhost:8000
```

---

# 🧪 Verificar Estado General

## Pods

```bash
kubectl get pods
```

## Services

```bash
kubectl get services
```

## Logs Backend

```bash
kubectl logs deployment/backend
```

---

# ⚠️ Problemas Comunes

## ERR_CONNECTION_REFUSED

Verificar que los comandos:

```bash
kubectl port-forward
```

estén ejecutándose.

---

## relation does not exist

La base de datos no fue inicializada correctamente.

Ejecutar nuevamente:

```txt
schema.sql
```

en PostgreSQL.

---

## CrashLoopBackOff

Ver logs:

```bash
kubectl logs NOMBRE_DEL_POD
```

---

## Gemini API Error

Verificar configuración:

```env
GEMINI_API_KEY
```

---

# 🔒 Seguridad Implementada

- JWT Authentication
- Rate Limiting
- Protección CORS
- WAF básico
- Headers HTTP seguros
- Protección XSS
- Protección SQL Injection

---

# 👨‍💻 Autor

TerraLogic AI  
Proyecto universitario de análisis agrícola inteligente con Inteligencia Artificial.

---

# 📄 Licencia

Proyecto con fines educativos y demostrativos.