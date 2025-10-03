#!/bin/bash

# Función para instalar minikube
install_minikube() {
    echo "Instalando Minikube..."
    
    # Verificar si ya está instalado
    if command -v minikube &> /dev/null; then
        echo "Minikube ya está instalado."
        return 0
    fi
    
    # Instalar Minikube según el sistema operativo
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "Instalando Minikube para Linux..."
        curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
        sudo install minikube-linux-amd64 /usr/local/bin/minikube
        rm minikube-linux-amd64
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "Instalando Minikube para macOS..."
        brew install minikube
    else
        echo "Sistema operativo no soportado para instalación automática."
        echo "Por favor, instala Minikube manualmente: https://minikube.sigs.k8s.io/docs/start/"
        return 1
    fi
    
    return 0
}

# Verificar si kubectl está instalado
if ! command -v kubectl &> /dev/null; then
    echo "kubectl no está instalado. Intentando instalar..."
    
    # Instalar kubectl según el sistema operativo
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "Instalando kubectl para Linux..."
        curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
        sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
        rm kubectl
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "Instalando kubectl para macOS..."
        brew install kubectl
    else
        echo "Error: No se pudo instalar kubectl automáticamente."
        echo "Por favor, instala kubectl manualmente: https://kubernetes.io/docs/tasks/tools/"
        exit 1
    fi
fi

# Verificar si hay un cluster de Kubernetes configurado
if ! kubectl cluster-info &> /dev/null; then
    echo "No se encontró un cluster de Kubernetes en ejecución."
    echo "Intentando iniciar Minikube..."
    
    # Verificar e instalar Minikube si es necesario
    if ! command -v minikube &> /dev/null; then
        install_minikube
        if [ $? -ne 0 ]; then
            exit 1
        fi
    fi
    
    # Iniciar Minikube
    echo "Iniciando Minikube..."
    if ! minikube start --driver=docker; then
        echo "No se pudo iniciar Minikube con el driver de Docker."
        echo "Intentando con el driver virtualbox..."
        if ! minikube start --driver=virtualbox; then
            echo "No se pudo iniciar Minikube con el driver de VirtualBox."
            echo "Por favor, instala Docker o VirtualBox y asegúrate de que estén en ejecución."
            exit 1
        fi
    fi
    
    # Configurar el contexto de kubectl
    kubectl config use-context minikube
    
    echo "Minikube iniciado correctamente."
fi

# Verificar nuevamente la conexión al cluster
if ! kubectl cluster-info &> /dev/null; then
    echo "Error: No se pudo conectar al cluster de Kubernetes."
    echo "Por favor, verifica la configuración e inténtalo de nuevo."
    exit 1
fi

# Hacer que los scripts sean ejecutables
chmod +x exam-simulator.sh run-exam.sh 2>/dev/null

# Iniciar el servidor web
clear
echo "================================================"
echo " SISTEMA DE ESTUDIO KUBERNETES"
echo "================================================"
echo ""
echo "Servidor iniciado en: http://localhost:8000"
echo ""
echo "Instrucciones:"
echo "1. Estudia las fichas de estudio"
echo "2. Completa todas las tarjetas"
echo "3. Haz clic en 'Iniciar Examen Práctico'"
echo ""
echo "Presiona Ctrl+C para detener el servidor"
echo ""

# Iniciar el servidor Python
python3 server.py 2>/dev/null || python server.py
