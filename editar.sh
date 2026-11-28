#!/bin/bash

# =========================================
# CORES
# =========================================
VERDE='\033[0;32m'
AMARELO='\033[1;33m'
AZUL='\033[0;34m'
VERMELHO='\033[0;31m'
CIANO='\033[0;36m'
SEM_COR='\033[0m'

# =========================================
# CAMINHOS
# =========================================
PROJETO="$HOME/monica-veiculos"
ARQUIVO_HTML="$PROJETO/public/index.html"
ARQUIVO_CSS="$PROJETO/public/css/style.css"
ARQUIVO_JS="$PROJETO/public/js/script.js"
LOG_SERVIDOR="$PROJETO/server.log"

# Caminho do backup na memória interna (Android)
BACKUP_DESTINO="$HOME/storage/shared/Download/MonicaVeiculos_Backup"

# =========================================
# FUNÇÃO: BACKUP AUTOMÁTICO
# =========================================
fazer_backup() {
    echo -e "\n${CIANO}📦 Atualizando backup na memória interna...${SEM_COR}"
    
    # Verifica se o Termux tem acesso à memória
    if [ ! -d "$HOME/storage/shared" ]; then
        echo -e "${VERMELHO}⚠️  Acesso à memória interna não configurado. Rode: termux-setup-storage${SEM_COR}"
        return
    fi

    # Cria a pasta de destino se não existir
    mkdir -p "$BACKUP_DESTINO"

    # Copia tudo (incluindo ocultos) de forma recursiva
    cp -a "$PROJETO"/. "$BACKUP_DESTINO"/

    if [ $? -eq 0 ]; then
        echo -e "${VERDE}✅ Backup salvo em: $BACKUP_DESTINO${SEM_COR}"
    else
        echo -e "${VERMELHO}❌ Falha ao salvar o backup.${SEM_COR}"
    fi
}

# =========================================
# FUNÇÃO: EDITAR ARQUIVO (nano em branco)
# =========================================
editar_arquivo() {
    local arquivo=$1
    local nome=$2

    mkdir -p "$(dirname "$arquivo")"
    [ ! -f "$arquivo" ] && touch "$arquivo"

    echo -e "\n${AMARELO}Limpando o conteúdo de ${nome}...${SEM_COR}"
    > "$arquivo"

    echo -e "${VERDE}Abrindo o nano. Cole seu código, salve (Ctrl+O, Enter) e saia (Ctrl+X).${SEM_COR}\n"
    sleep 1
    nano "$arquivo"
    
    # Após sair do nano, faz o backup automaticamente
    fazer_backup
    
    echo -e "\n${AMARELO}Pressione Enter para voltar ao menu...${SEM_COR}"
    read
}

# =========================================
# FUNÇÃO: ABRIR SERVIDOR LOCAL
# =========================================
abrir_servidor() {
    echo -e "\n${AZUL}========================================${SEM_COR}"
    echo -e "${AMARELO}   🌐 SERVIDOR LOCAL - MÔNICA FRANCO${SEM_COR}"
    echo -e "${AZUL}========================================${SEM_COR}\n"

    cd "$PROJETO" || { echo -e "${VERMELHO}❌ Pasta do projeto não encontrada.${SEM_COR}"; return; }

    if ! command -v node &>/dev/null; then
        echo -e "${VERMELHO}❌ Node.js não encontrado. Instale com: pkg install nodejs-lts${SEM_COR}"
        return
    fi

    if [ ! -f "$PROJETO/server.js" ]; then
        echo -e "${VERMELHO}❌ server.js não encontrado em $PROJETO.${SEM_COR}"
        return
    fi

    if pgrep -f "node server.js" &>/dev/null; then
        echo -e "${AMARELO}⚠️  Já existe um servidor rodando.${SEM_COR}"
        echo -e "👉 Acesse: ${CIANO}http://localhost:3000${SEM_COR}"
        echo -e "\n${AMARELO}Pressione Enter para voltar...${SEM_COR}"
        read
        return
    fi

    echo -e "${CIANO}🚀 Iniciando servidor em segundo plano...${SEM_COR}"
    nohup node server.js > "$LOG_SERVIDOR" 2>&1 &
    sleep 2

    if pgrep -f "node server.js" &>/dev/null; then
        echo -e "\n${VERDE}✅ Servidor rodando!${SEM_COR}"
        echo -e "👉 Local:  ${CIANO}http://localhost:3000${SEM_COR}"
        echo -e "👉 Rede:   ${CIANO}http://$(hostname -I 2>/dev/null | awk '{print $1}'):3000${SEM_COR}"
        echo -e "\n${AMARELO}📱 Abra o Chrome e acesse http://localhost:3000${SEM_COR}"
        echo -e "${AMARELO}📋 Logs: $LOG_SERVIDOR${SEM_COR}"
    else
        echo -e "\n${VERMELHO}❌ O servidor não subiu. Verifique o log:${SEM_COR}"
        echo -e "   cat $LOG_SERVIDOR"
        tail -n 10 "$LOG_SERVIDOR" 2>/dev/null
    fi

    echo -e "\n${AMARELO}Pressione Enter para voltar ao menu...${SEM_COR}"
    read
}

# =========================================
# FUNÇÃO: PARAR SERVIDOR
# =========================================
parar_servidor() {
    if pgrep -f "node server.js" &>/dev/null; then
        echo -e "\n${AMARELO}🛑 Parando servidor...${SEM_COR}"
        pkill -f "node server.js"
        sleep 1
        if pgrep -f "node server.js" &>/dev/null; then
            echo -e "${VERMELHO}❌ Não foi possível parar. Tente: pkill node${SEM_COR}"
        else
            echo -e "${VERDE}✅ Servidor parado.${SEM_COR}"
        fi
    else
        echo -e "\n${AMARELO}ℹ️  Nenhum servidor rodando.${SEM_COR}"
    fi
    echo -e "\n${AMARELO}Pressione Enter para voltar...${SEM_COR}"
    read
}

# =========================================
# FUNÇÃO: DEPLOY (Git + Vercel)
# =========================================
fazer_deploy() {
    echo -e "\n${AZUL}========================================${SEM_COR}"
    echo -e "${AMARELO}   🚀 DEPLOY - MÔNICA FRANCO${SEM_COR}"
    echo -e "${AZUL}========================================${SEM_COR}\n"

    cd "$PROJETO" || { echo -e "${VERMELHO}❌ Pasta do projeto não encontrada.${SEM_COR}"; return; }

    if [ ! -d ".git" ]; then
        echo -e "${VERMELHO}❌ Este diretório não é um repositório Git.${SEM_COR}"
        return
    fi

    echo -e "${CIANO}📦 Adicionando alterações ao Git...${SEM_COR}"
    git add .

    read -p "Mensagem do commit (Enter para padrão): " msg
    [ -z "$msg" ] && msg="Deploy automático: $(date +'%d/%m/%Y %H:%M')"

    git commit -m "$msg"

    if [ $? -ne 0 ]; then
        echo -e "${AMARELO}⚠️  Nada para commitar ou commit falhou. Continuando...${SEM_COR}"
    fi

    echo -e "\n${CIANO}📤 Enviando para o GitHub...${SEM_COR}"
    git push origin main 2>/dev/null || git push origin master

    if [ $? -eq 0 ]; then
        echo -e "${VERDE}✅ Push concluído.${SEM_COR}"
    else
        echo -e "${VERMELHO}❌ Falha no push. Verifique suas credenciais.${SEM_COR}"
    fi

    if command -v vercel &>/dev/null; then
        echo -e "\n${CIANO}🌐 Publicando no Vercel...${SEM_COR}"
        vercel --prod --yes
        if [ $? -eq 0 ]; then
            echo -e "${VERDE}✅ Deploy no Vercel concluído!${SEM_COR}"
        else
            echo -e "${VERMELHO}❌ Falha no deploy do Vercel.${SEM_COR}"
        fi
    else
        echo -e "\n${AMARELO}ℹ️  Vercel CLI não instalado. O deploy automático via GitHub já foi disparado pelo push.${SEM_COR}"
        echo -e "${AMARELO}   Para instalar: npm install -g vercel${SEM_COR}"
    fi

    echo -e "\n${VERDE}Pressione Enter para voltar ao menu...${SEM_COR}"
    read
}

# =========================================
# MENU PRINCIPAL
# =========================================
while true; do
    clear
    echo -e "${AZUL}========================================${SEM_COR}"
    echo -e "${AMARELO}   EDITOR & DEPLOY - MÔNICA FRANCO${SEM_COR}"
    echo -e "${AZUL}========================================${SEM_COR}"
    echo ""
    echo -e "  ${VERDE}1)${SEM_COR} Editar ${AMARELO}index.html${SEM_COR} (HTML)"
    echo -e "  ${VERDE}2)${SEM_COR} Editar ${AMARELO}style.css${SEM_COR} (CSS)"
    echo -e "  ${VERDE}3)${SEM_COR} Editar ${AMARELO}script.js${SEM_COR} (JavaScript)"
    echo ""
    echo -e "  ${CIANO}4)${SEM_COR} ${CIANO}🚀 Fazer Deploy (Git + Vercel)${SEM_COR}"
    echo -e "  ${CIANO}5)${SEM_COR} ${CIANO}🌐 Abrir Servidor Local${SEM_COR}"
    echo -e "  ${AMARELO}6)${SEM_COR} ${AMARELO}🛑 Parar Servidor${SEM_COR}"
    echo -e "  ${CIANO}7)${SEM_COR} ${CIANO}📦 Fazer Backup Manual${SEM_COR}"
    echo ""
    echo -e "  ${VERMELHO}0)${SEM_COR} Sair"
    echo ""
    echo -e "${AZUL}========================================${SEM_COR}"

    read -p "Escolha uma opção: " opcao

    case $opcao in
        1) editar_arquivo "$ARQUIVO_HTML" "index.html" ;;
        2) editar_arquivo "$ARQUIVO_CSS" "style.css" ;;
        3) editar_arquivo "$ARQUIVO_JS" "script.js" ;;
        4) fazer_deploy ;;
        5) abrir_servidor ;;
        6) parar_servidor ;;
        7) fazer_backup; echo -e "\n${AMARELO}Pressione Enter para voltar...${SEM_COR}"; read ;;
        0) echo -e "\n${VERDE}Saindo... Até mais!${SEM_COR}"; exit 0 ;;
        *) echo -e "\n${VERMELHO}Opção inválida!${SEM_COR}"; sleep 2 ;;
    esac
done
