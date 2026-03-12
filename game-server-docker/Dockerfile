FROM ubuntu:22.04

RUN apt-get update && apt-get install -y libstdc++6 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY MultiPlayerGame.x86_64 .

RUN chmod +x MultiPlayerGame.x86_64

EXPOSE 4242

CMD ["./MultiPlayerGame.x86_64", "--headless"]

