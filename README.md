# Python 开发部署实训作业

课程作业三：用 Django 写一个最简单的 Web 应用，访问 8000 端口返回固定文本「Python 开发部署实训作业」。
项目用 Git 管理并上传到 GitHub，用 Docker 打包成容器运行，最后用 deploy.sh 做一键部署。

## 环境

- Ubuntu 24.04（VirtualBox 虚拟机）
- Python 3.12
- Django 4.2
- Git
- Docker

## 项目结构

```
mysite/
├── manage.py
├── mysite/          # 项目配置：settings.py、urls.py、wsgi.py
├── app/             # 业务应用：views.py、urls.py
├── requirements.txt # Django==4.2.*、gunicorn==21.2.0
├── Dockerfile
├── deploy.sh
├── .env.example
├── .gitignore
└── README.md
```

## 本地运行

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

cp .env.example .env
# 把 .env 里的值换成自己的 SECRET_KEY
export DJANGO_SECRET_KEY=$(grep DJANGO_SECRET_KEY .env | cut -d= -f2)

python manage.py runserver 0.0.0.0:8000
```

另开一个终端验证：

```bash
curl http://127.0.0.1:8000/
# 返回：Python 开发部署实训作业
```

## 上传 GitHub

仓库地址：https://github.com/wick656/mysite

```bash
git init -b main
git add .
git commit -m "init: Django 开发部署实训作业"
git remote add origin https://github.com/wick656/mysite.git
git push -u origin main
```

`.gitignore` 里排除了 `.venv/`、`db.sqlite3`、`.env`、`__pycache__/`，这些文件不会进仓库。

## Docker 容器化部署

```bash
docker build -t django-demo:latest .

docker run -d -p 8000:8000 --name django-demo \
    -e DJANGO_SECRET_KEY=$(grep DJANGO_SECRET_KEY .env | cut -d= -f2) \
    django-demo:latest

docker ps
docker logs django-demo
curl http://127.0.0.1:8000/
```

几个地方要注意：

- 容器里用 gunicorn 启动，不用 runserver
- 要绑定 `0.0.0.0:8000`，只绑 `127.0.0.1` 的话容器外访问不到
- Dockerfile 里 `collectstatic` 也需要 SECRET_KEY，所以构建时临时给了一个值

## 一键部署（deploy.sh）

```bash
chmod +x deploy.sh
./deploy.sh
```

脚本做三件事：拉取最新代码（`git fetch --all` + `git reset --hard origin/main`）→ 重新构建镜像 → 停掉旧容器再起新容器。

## 遇到的问题

- `settings.py` 里 `SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]`，环境变量没设置会直接报 KeyError，运行前要先 export
- 构建镜像执行 `collectstatic` 时也需要 SECRET_KEY，所以在 Dockerfile 的 RUN 里临时给了一个，只在构建阶段用
- 第一次 `docker build` 装依赖比较慢，后面有缓存就快了
- 改完代码重新跑一遍 `./deploy.sh` 就行
