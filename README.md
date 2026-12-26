# Python 开发部署实训作业

用 Django 4.2 写的一个最简单的 Web 应用：访问 8000 端口，返回固定文本「Python 开发部署实训作业」。
另外用 Git 管理代码、用 Docker 容器化，并用一个 sh 脚本完成自动部署。

## 一、环境要求

- Linux（本作业在 WSL2 Ubuntu 里完成）
- Python 3.11
- Django 4.2（LTS）
- Git
- Docker

## 二、项目结构

```
mysite/
├── manage.py
├── mysite/          # 项目配置：settings.py、urls.py、wsgi.py
├── app/             # 业务应用：views.py、urls.py
├── requirements.txt
├── Dockerfile
├── deploy.sh
├── .env.example
└── README.md
```

## 三、本地运行

```bash
# 1. 创建并激活虚拟环境
python3.11 -m venv .venv
source .venv/bin/activate

# 2. 安装依赖
pip install -r requirements.txt

# 3. 设置密钥（settings.py 里从环境变量读取）
cp .env.example .env
export DJANGO_SECRET_KEY=$(grep DJANGO_SECRET_KEY .env | cut -d= -f2)

# 4. 启动开发服务器
python manage.py runserver 0.0.0.0:8000

# 5. 验证
curl http://127.0.0.1:8000/
# 返回：Python 开发部署实训作业
```

## 四、用 Git 管理并上传 GitHub

```bash
git init
git add .
git commit -m "init: django demo"
git remote add origin <你的仓库地址>
git push -u origin main
```

`.gitignore` 已排除 `.venv/`、`db.sqlite3`、`.env`，这些文件不会进入仓库。

## 五、Docker 容器化部署

```bash
# 构建镜像
docker build -t django-demo:latest .

# 运行容器（密钥通过环境变量传入）
docker run -d -p 8000:8000 --name django-demo \
    -e DJANGO_SECRET_KEY=your-secret-key \
    django-demo:latest

# 验证
docker ps                      # STATUS 显示 Up
docker logs -f django-demo     # 无报错
curl http://127.0.0.1:8000/    # 返回：Python 开发部署实训作业
```

几个要点：

- 启动命令用 gunicorn（生产服务器），不用 runserver
- 绑定地址写 `0.0.0.0:8000`，不能只绑 `127.0.0.1`，否则容器外访问不通
- `Dockerfile` 里执行了 `collectstatic --noinput`，静态文件收集到 `staticfiles/`

## 六、自动化部署（deploy.sh）

先把 `DJANGO_SECRET_KEY` 写进项目根目录的 `.env` 文件（该文件不提交到 Git），然后执行：

```bash
chmod +x deploy.sh
./deploy.sh
```

脚本按三步执行：

1. **拉取代码**：`git fetch --all` + `git reset --hard origin/main`
2. **构建镜像**：`docker build -t django-demo:latest .`
3. **重启容器**：`docker stop` / `docker rm` 旧容器，再 `docker run` 新容器

## 七、踩坑记录

- `SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]` 如果环境变量没设置，启动会报 KeyError，运行前要先导出
- 构建镜像时 `collectstatic` 也需要 SECRET_KEY，所以在 Dockerfile 的 RUN 里临时给了一个值，只在构建阶段用
- 修改代码后重新部署，把 `deploy.sh` 再跑一遍即可
