#!/bin/bash

# Función para abrir una nueva terminal
exec_in_terminal() {
    local cmd="$1"
    
    if [ -n "$DISPLAY" ]; then
        # Entorno gráfico disponible
        if command -v gnome-terminal &> /dev/null; then
            gnome-terminal -- bash -c "$cmd; read -p 'Presiona Enter para cerrar esta ventana...'"
            return 0
        elif command -v konsole &> /dev/null; then
            konsole -e "bash -c '$cmd; read -p \"Presiona Enter para cerrar esta ventana...\"'"
            return 0
        elif command -v xterm &> /dev/null; then
            xterm -e "bash -c '$cmd; read -p \"Presiona Enter para cerrar esta ventana...\"'"
            return 0
        elif command -v x-terminal-emulator &> /dev/null; then
            x-terminal-emulator -e "bash -c '$cmd; read -p \"Presiona Enter para cerrar esta ventana...\"'"
            return 0
        fi
    fi
    
    # Si no se pudo abrir una nueva terminal, ejecutar en la actual
    echo "No se pudo abrir una nueva terminal. Ejecutando en la terminal actual..."
    echo ""
    eval "$cmd"
    read -p "Presiona Enter para continuar..."
}

# Función principal del examen
run_exam() {
    clear
    echo "================================================"
    echo " PREPARÁNDOSE PARA EL EXAMEN PRÁCTICO"
    echo "================================================"
    echo ""
    echo "Este examen práctico de Kubernetes consta de varias tareas que"
    echo "deberás completar en un tiempo limitado."
    echo ""
    echo "Requisitos:"
    echo "- Tener kubectl instalado y configurado"
    echo "- Tener permisos para crear y modificar recursos en el cluster"
    echo "- Tener un cluster de Kubernetes en ejecución"
    echo ""

    # Verificar la conexión al cluster
    echo "Verificando la conexión al cluster de Kubernetes..."
    if ! kubectl cluster-info &> /dev/null; then
        echo "Error: No se pudo conectar al cluster de Kubernetes."
        echo "Asegúrate de que tienes un cluster en ejecución y que kubectl está configurado correctamente."
        read -p "Presiona Enter para salir..."
        exit 1
    fi

    echo "Conexión al cluster verificada correctamente."
    echo ""

    # Preguntar si desea continuar
    read -p "¿Estás listo para comenzar el examen? (s/n): " respuesta
    if [ "$respuesta" != "s" ] && [ "$respuesta" != "S" ]; then
        echo "Examen cancelado."
        exit 0
    fi

    # Limpiar la pantalla
    clear

    # Iniciar el examen
    echo "Iniciando el examen práctico..."
    echo ""
    chmod +x exam-simulator.sh
    ./exam-simulator.sh

    # Mensaje al finalizar el examen
    echo ""
    echo "================================================"
    echo " EXAMEN FINALIZADO"
    echo "================================================"
    echo ""
    echo "¡Has completado el examen práctico!"
    echo "Revisa los resultados de las tareas y verifica que todo esté correcto."
    echo ""
    read -p "Presiona Enter para salir..."
}

# Verificar si se está ejecutando en una terminal
tty -s
if [ $? -ne 0 ]; then
    # Si no hay terminal, abrir una nueva terminal
    exec_in_terminal "cd '$PWD' && ./run-exam.sh --in-terminal"
    exit 0
fi

# Ejecutar el examen
run_exam
