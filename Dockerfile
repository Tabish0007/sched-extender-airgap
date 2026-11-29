FROM python:3.12-slim
WORKDIR /app
COPY chart/app.py /app/app.py
RUN useradd -u 10001 -m app && chown -R app:app /app
USER 10001
EXPOSE 8888
CMD ["python", "/app/app.py"]
