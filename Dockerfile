FROM python:3.14-slim

WORKDIR /app

RUN pip install "fastapi[standard]"

COPY vendor_app.py .

CMD ["fastapi", "run", "vendor_app.py", "--port", "8000"]
