# Simulador INCC — Deploy via GitHub Container Registry + Traefik

Fluxo: você dá `push` no GitHub → o Actions constrói a imagem e publica no **ghcr.io** → no VPS você só faz `docker compose pull && up`.

```
simulador-docker/
├── index.html                       ← Aplicação
├── nginx.conf                       ← Config do Nginx (porta 80)
├── Dockerfile                       ← Empacota o HTML no Nginx
├── .dockerignore
├── docker-compose.yml               ← VAI NO VPS (só puxa a imagem + Traefik)
└── .github/workflows/
    └── docker-publish.yml           ← Build automático no GitHub
```

---

## 1️⃣ Subir o projeto no GitHub

```bash
cd simulador-docker
git init
git add .
git commit -m "Simulador INCC"
git branch -M main
git remote add origin https://github.com/portalmemude-ops/calculadora-incc.git
git push -u origin main
```

O push dispara o workflow. Acompanhe em **Actions** no GitHub.
Ao terminar, a imagem fica em:
```
ghcr.io/portalmemude-ops/calculadora-incc:latest
```

> **Tornar o pacote público** (recomendado p/ não precisar de login no VPS):
> GitHub → organização **portalmemude-ops** → **Packages** → `calculadora-incc` → *Package settings* → *Change visibility* → **Public**.

---

## 2️⃣ Configurar o VPS

O `docker-compose.yml` já aponta para `ghcr.io/portalmemude-ops/calculadora-incc:latest`. No VPS:

```bash
mkdir -p /opt/simulador-incc
cd /opt/simulador-incc
nano docker-compose.yml          # cole o conteúdo (já editado)

# Se o pacote for PRIVADO, faça login antes (token com escopo read:packages):
# echo SEU_TOKEN | docker login ghcr.io -u portalmemude-ops --password-stdin

docker compose pull
docker compose up -d
```

---

## 3️⃣ DNS na Hostinger

```
Tipo: A   |   Nome: incc   |   Valor: <IP do VPS>
```

Pronto: **https://incc.memudecore.com.br** (Traefik emite o SSL automaticamente).

---

## 🔄 Atualizar a aplicação depois

```bash
# Na sua máquina: edite index.html, commit e push
git add index.html && git commit -m "ajustes" && git push

# No VPS, após o Actions terminar:
cd /opt/simulador-incc
docker compose pull && docker compose up -d
```

---

## ⚙️ Ajustar nomes do Traefik (se necessário)

Os valores padrão usados no `docker-compose.yml` são `traefik` (rede), `web`/`websecure` (entrypoints) e `letsencrypt` (certresolver). Para conferir os do seu VPS:

```bash
docker network ls | grep -i traefik
docker inspect traefik | grep -iE 'entryPoints|certresolver'
```
