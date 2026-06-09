FROM node:20-alpine
ARG SERVER_PLUGINS="https://github.com/fuwei99/cloud-saves.git"

RUN apk add --no-cache git bash python3 make g++
WORKDIR /app

# 光明正大拉取官方原版
RUN git clone https://github.com/SillyTavern/SillyTavern.git .
RUN npm install

# 修复配置并开启插件功能
RUN mkdir -p config && \
    cp default/config.yaml config/config.yaml && \
    sed -i 's/enableServerPlugins: false/enableServerPlugins: true/g' config/config.yaml && \
    sed -i 's/enableServerPluginsAutoUpdate: true/enableServerPluginsAutoUpdate: false/g' config/config.yaml && \
    ln -sf ./config/config.yaml config.yaml

# 安装云存档服务端插件
RUN for url in $SERVER_PLUGINS; do \
        plugin_name=$(basename "$url" .git); \
        git clone "$url" "plugins/$plugin_name"; \
        cd "plugins/$plugin_name"; \
        if [ -f "package.json" ]; then npm install; fi; \
        cd ../.. ; \
    done

# Render 会自动分配 PORT 环境变量，不需要我们写死 7860
ENV LISTEN=0.0.0.0

COPY start.sh /app/start.sh
RUN sed -i 's/\r$//' /app/start.sh && chmod +x /app/start.sh

CMD ["/app/start.sh"]
