#!/bin/bash

# Cores para o terminal
VERDE='\033[0;32m'
VERMELHO='\033[0;31m'
SEM_COR='\033[0m'

# Pastas
ORIGEM="$HOME/monica-veiculos/public"
DESTINO="$HOME/storage/shared/MonicaVeiculos"

echo -e "${VERDE}Iniciando cópia do site para a memória interna...${SEM_COR}"

# Verifica se a pasta de origem existe
if [ ! -d "$ORIGEM" ]; then
    echo -e "${VERMELHO}Erro: A pasta $ORIGEM não foi encontrada.${SEM_COR}"
    exit 1
fi

# Cria a pasta de destino se não existir
mkdir -p "$DESTINO"

# Copia os arquivos (-r para pastas, -v para mostrar o que está copiando)
cp -r "$ORIGEM"/* "$DESTINO/"

if [ $? -eq 0 ]; then
    echo -e "\n${VERDE}✅ Cópia concluída com sucesso!${SEM_COR}"
    echo -e "📁 Os arquivos estão na pasta: ${VERDE}Armazenamento Interno/MonicaVeiculos${SEM_COR}"
    echo -e "👉 Para visualizar no celular, abra o gerenciador de arquivos ou acesse pelo Chrome."
else
    echo -e "\n${VERMELHO}❌ Ocorreu um erro durante a cópia.${SEM_COR}"
fi
