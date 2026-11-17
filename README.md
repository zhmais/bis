# BIS

App Flutter (Android, iOS e **web**) de pedidos/força de vendas. Os dados do ERP vêm do Oracle via a API Laravel em [`bis_painel`](../bis_painel) (`/bis_painel/api/...`).

Na web, o app é servido pelo PHP embutido com `web/router.php`, que faz **proxy same-origin** para a API (evita CORS). Host/porta salvos em **Configurações** são o alvo real desse proxy.

## Arquitetura local (web)

```
Oracle (listener :1521, service ORCL)
        ↑
bis_painel  →  php -S ...:8082 local-router.php
        ↑  (proxy /bis_painel)
BIS web     →  php -S ...:5050 router.php   (build/web)
        ↑
navegador   →  http://127.0.0.1:5050
```

## Pré-requisitos

| Componente | Observação |
|---|---|
| **Flutter** | SDK instalado (`flutter doctor`) |
| **PHP 7.4+** | Extensões **oci8** (ou PDO_OCI) e **curl** |
| **Composer** | Só se `bis_painel/vendor` ainda não existir |
| **Oracle** | Listener acessível; service/SID conforme o `.env` do painel |
| **bis_painel** | Clone/pasta irmã (ex.: `Downloads/bis_painel`) |

Confirme as extensões:

```powershell
php -m | findstr /i "oci curl"
```

---

## 1. Oracle — listener e serviço

O painel conecta em `127.0.0.1:1521` com service name `ORCL` (veja `bis_painel/.env` e `bis_painel/config/database.php`).

1. Suba o banco / serviços Oracle (OracleService*, etc.).
2. Garanta o listener:

```powershell
lsnrctl status
# se estiver parado:
lsnrctl start
```

Deve aparecer atendimento em `HOST=127.0.0.1` / `PORT=1521` e o service (ex.: `ORCL` ou o nome da instância) como **READY**.

3. No `bis_painel/.env` (mínimo):

```env
DB_CONNECTION=oracle
DB_SERVICE_NAME=ORCL
```

Usuário/senha e host padrão estão em `config/database.php` (conexão `oracle`). Ajuste se o ambiente for diferente.

---

## 2. Subir a API (`bis_painel`)

Na pasta do painel:

```powershell
cd C:\Users\Padrao\Downloads\bis_painel

# se ainda não instalou dependências:
# composer install

php -S 0.0.0.0:8082 local-router.php
```

O `local-router.php` exige o prefixo `/bis_painel` e encaminha para o Laravel.

Teste rápido (deve responder JSON ou erro de negócio da API, não 404 do router):

```text
http://127.0.0.1:8082/bis_painel/api/login
```

Deixe esse terminal aberto enquanto usar o app.

---

## 3. Build da versão web (este repositório)

```powershell
cd C:\Users\Padrao\Downloads\bis
flutter pub get
flutter build web --release
```

O Flutter copia `web/` (incluindo `router.php`) para `build/web/`. Se o proxy não existir no build:

```powershell
Copy-Item web\router.php build\web\router.php -Force
```

---

## 4. Servir o app web

Em **outro** terminal:

```powershell
cd C:\Users\Padrao\Downloads\bis\build\web
php -S 127.0.0.1:5050 router.php
```

Abra no navegador: **http://127.0.0.1:5050**

### Configuração no app

Em **Configurações**, aponte para a API local:

| Campo | Valor local |
|---|---|
| Host | `http://127.0.0.1` |
| Porta | `8082` |

Na web o cliente HTTP usa a origem da página (`5050`); o `router.php` encaminha `/bis_painel` para `http://127.0.0.1:8082` com base nesse host/porta (query `bis_api_base` / header `X-BIS-API-Base`).

---

## Ordem resumida

1. `lsnrctl status` — Oracle listener em `:1521`
2. `php -S 0.0.0.0:8082 local-router.php` em `bis_painel`
3. `flutter build web --release` em `bis`
4. `php -S 127.0.0.1:5050 router.php` em `bis/build/web`
5. Abrir `http://127.0.0.1:5050` e salvar host/porta da API

## Troubleshooting rápido

| Sintoma | O que checar |
|---|---|
| Login / API “não configurado” | Host/porta salvos nas Configurações do app |
| Timeout / conexão recusada na API | Processo PHP do painel na `:8082` |
| Erro OCI / ORA-12541 | Listener Oracle (`lsnrctl status`) |
| CORS / falha de fetch na web | Servir pelo `router.php` (não abrir `index.html` como arquivo) |
| Mudança no Dart não aparece | Rodar de novo `flutter build web --release` |

## Android / iOS

Nas plataformas nativas o app chama a API diretamente (`host` + `porta` + `/bis_painel/api/...`), sem o proxy PHP. A regra de negócio e o backend são os mesmos; só o transporte na web passa pelo `router.php`.
