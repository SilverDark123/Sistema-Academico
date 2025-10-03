FROM node:20.19.4

# Establecer directorio de trabajo
WORKDIR /app

# Copiar package.json y package-lock.json
COPY academico-app/package*.json ./

# Instalar dependencias
RUN npm install

# Copiar el resto del código
COPY academico-app/ ./

# Exponer puerto
EXPOSE 3000

# Comando de inicio
CMD ["npm", "start"]