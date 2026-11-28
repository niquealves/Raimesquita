#!/bin/bash

# Cores
VERDE='\033[0;32m'
VERMELHO='\033[0;31m'
AMARELO='\033[1;33m'
SEM_COR='\033[0m'

# Caminhos
ORIGEM="$HOME/monica-veiculos"
DESTINO="$HOME/storage/shared/MonicaVeiculos_Backup"

echo -e "${AMARELO}📦 Iniciando backup completo do projeto...${SEM_COR}\n"

# 1. Verifica se o Termux tem acesso ao armazenamento
if [ ! -d "$HOME/storage/shared" ]; then
    echo -e "${VERMELHO}❌ Erro: O Termux não tem acesso à memória interna.${SEM_COR}"
    echo -e "👉 Rode primeiro: ${AMARELO}termux-setup-storage${SEM_COR}"
    exit 1
fi

# 2. Verifica se a pasta de origem existe
if [ ! -d "$ORIGEM" ]; then
    echo -e "${VERMELHO}❌ Erro: A pasta do projeto não foi encontrada em $ORIGEM.${SEM_COR}"
    exit 1
fi

# 3. Limpa a pasta de destino antiga (para não acumular lixo) e recria
echo -e "🧹 Limpando backups antigos..."
rm -rf "$DESTINO"
mkdir -p "$DESTINO"

# 4. Copia tudo (incluindo pastas vazias e arquivos ocultos)
echo -e "🚚 Copiando arquivos..."
# O 'cp -a' preserva as permissões, datas e copia ocultos
cp -a "$ORIGEM"/. "$DESTINO"/

if [ $? -eq 0 ]; then
    echo -e "\n${VERDE}✅ Backup concluído com sucesso!${SEM_COR}"
    echo -e "📁 Destino: ${AMARELO}Armazenamento Interno/MonicaVeiculos_Backup${SEM_COR}"
    
    # Mostra a estrutura copiada na tela para você conferir
    echo -e "\n${AMARELO}Estrutura copiada:${SEM_COR}"
    ls -R "$DESTINO" | head -n 20
else
    echo -e "\n${VERMELHO}❌ Ocorreu um erro durante a cópia.${SEM_COR}"
fi
