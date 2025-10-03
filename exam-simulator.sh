#!/bin/bash
# Script de Simulación de Examen Práctico de Kubernetes (CKA/CKAD)
# Requiere un cluster limpio (Minikube o similar)

# --- Variables y Configuración ---
EXAMEN_DURACION_MIN=20  # Establece un límite de tiempo de 20 minutos (¡ajusta esto!)
RELOJ_INICIO=$(date +%s)
NAMESPACE="prod"
DEPLOYMENT_NAME="api-app"
PVC_NAME="data-claim"
RESOURCE_QUOTA_NAME="team-quota"

# Variables para el sistema de puntuación
declare -A PUNTUACIONES=(
    ["tarea1"]=0
    ["tarea2"]=0
    ["tarea3"]=0
    ["tarea4"]=0
    ["tarea5"]=0
    ["tarea6"]=0
)
MAX_PUNTOS=25  # Puntos totales posibles

# Función para verificar y puntuar una tarea
verificar_tarea() {
    local tarea=$1
    local comando=$2
    local valor_puntos=$3
    
    echo ""
    echo "🔍 Verificando tarea $tarea..."
    
    if eval "$comando" &>/dev/null; then
        echo "✅ ¡Tarea $tarea completada correctamente! (+$valor_puntos puntos)"
        PUNTUACIONES["$tarea"]=$valor_puntos
        return 0
    else
        echo "❌ La tarea $tarea no se completó correctamente (0 puntos)"
        return 1
    fi
}

# Función para mostrar el resumen de puntuación
mostrar_resumen() {
    local total_puntos=0
    local porcentaje=0
    local fecha=$(date +"%Y-%m-%d_%H-%M-%S")
    local archivo_resultados="resultado_examen_${fecha}.txt"
    
    # Crear directorio de resultados si no existe
    mkdir -p "resultados_examenes"
    
    # Verificar si podemos escribir en el directorio
    if [ ! -w "resultados_examenes" ]; then
        echo "⚠️  No se pueden guardar los resultados. No hay permisos de escritura en el directorio."
        return 1
    fi
    
    # Ruta completa del archivo de resultados
    local ruta_resultados="$(pwd)/resultados_examenes/${archivo_resultados}"
    
    # Crear encabezado del resumen
    echo ""
    echo "📊 ===== RESUMEN DE PUNTUACIÓN ====="
    echo ""
    
    # Mostrar puntuación por tarea con descripciones amigables
    echo "TAREAS Y PUNTUACIÓN:"
    echo "1. Configuración y Despliegue (${PUNTUACIONES[tarea1]}/3 puntos)"
    echo "2. Exponer Aplicación (${PUNTUACIONES[tarea2]}/4 puntos)"
    echo "3. Escalado y Logs (${PUNTUACIONES[tarea3]}/4 puntos)"
    echo "4. Persistencia de Datos (${PUNTUACIONES[tarea4]}/4 puntos)"
    echo "5. Gestión de Recursos (${PUNTUACIONES[tarea5]}/5 puntos)"
    echo "6. Limpieza (${PUNTUACIONES[tarea6]}/5 puntos)"
    
    # Calcular puntuación total y porcentaje
    for tarea in "${!PUNTUACIONES[@]}"; do
        total_puntos=$((total_puntos + ${PUNTUACIONES[$tarea]}))
    done
    
    porcentaje=$(( (total_puntos * 100) / MAX_PUNTOS ))
    
    # Mostrar resumen
    echo ""
    echo "📈 PUNTUACIÓN TOTAL: $total_puntos / $MAX_PUNTOS (${porcentaje}%)"
    
    # Mostrar retroalimentación según el puntaje
    local retroalimentacion=""
    if [ $porcentaje -ge 90 ]; then
        retroalimentacion="🎉 ¡Excelente trabajo! Has aprobado con honores."
    elif [ $porcentaje -ge 70 ]; then
        retroalimentacion="👍 ¡Buen trabajo! Has aprobado el examen."
    elif [ $porcentaje -ge 50 ]; then
        retroalimentacion="🤔 Aprobado, pero hay margen de mejora. Revisa los conceptos básicos."
    else
        retroalimentacion="📚 Necesitas más práctica. Te recomendamos repasar los conceptos fundamentales."
    fi
    
    echo "💬 $retroalimentacion"
    
    # Crear archivo de resultados detallado
    {
        echo "=== RESULTADO DEL EXAMEN PRÁCTICO DE KUBERNETES ==="
        echo "Fecha y hora: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "Tiempo transcurrido: $(($(date +%s) - RELOJ_INICIO)) segundos"
        echo ""
        echo "📊 PUNTUACIÓN FINAL: $total_puntos / $MAX_PUNTOS (${porcentaje}%)"
        echo ""
        echo "📝 DETALLE DE PUNTUACIÓN:"
        echo "1. Configuración y Despliegue: ${PUNTUACIONES[tarea1]}/3 puntos"
        echo "2. Exponer Aplicación: ${PUNTUACIONES[tarea2]}/4 puntos"
        echo "3. Escalado y Logs: ${PUNTUACIONES[tarea3]}/4 puntos"
        echo "4. Persistencia de Datos: ${PUNTUACIONES[tarea4]}/4 puntos"
        echo "5. Gestión de Recursos: ${PUNTUACIONES[tarea5]}/5 puntos"
        echo "6. Limpieza: ${PUNTUACIONES[tarea6]}/5 puntos"
        echo ""
        echo "📌 RETROALIMENTACIÓN:"
        echo "$retroalimentacion"
        echo ""
        echo "🔍 SUGERENCIAS:"
        if [ ${PUNTUACIONES[tarea1]} -lt 3 ]; then
            echo "- Practica la creación de Deployments y la configuración de réplicas"
        fi
        if [ ${PUNTUACIONES[tarea2]} -lt 4 ]; then
            echo "- Repasa la creación de Services y cómo exponer aplicaciones"
        fi
        if [ ${PUNTUACIONES[tarea3]} -lt 4 ]; then
            echo "- Practica el escalado de aplicaciones y el análisis de logs"
        fi
        if [ ${PUNTUACIONES[tarea4]} -lt 4 ]; then
            echo "- Revisa cómo crear y montar volúmenes persistentes"
        fi
        if [ ${PUNTUACIONES[tarea5]} -lt 5 ]; then
            echo "- Estudia cómo configurar límites de recursos y cuotas"
        fi
        if [ ${PUNTUACIONES[tarea6]} -lt 5 ]; then
            echo "- Practica la limpieza de recursos en Kubernetes"
        fi
        echo ""
        echo "🏆 ¡Sigue practicando y mejorando tus habilidades en Kubernetes!"
    } > "$ruta_resultados"
    
    # Verificar si el archivo se creó correctamente
    if [ -f "$ruta_resultados" ]; then
        echo ""
        echo "✅ Los resultados detallados se han guardado en:"
        echo "   $ruta_resultados"
        echo ""
        echo "📋 Para ver los resultados, ejecuta:"
        echo "   cat \"$ruta_resultados\""
    else
        echo ""
        echo "⚠️  No se pudo guardar el archivo de resultados. Verifica los permisos de escritura."
    fi
}

# Función para leer entrada del usuario con un mensaje personalizado
function read_command() {
    local prompt="$1"
    local command
    echo ""
    echo "🔧 $prompt"
    echo "Escribe tu comando (o 'siguiente' para continuar):"
    while true; do
        read -p "$ " command
        if [ "$command" = "siguiente" ] || [ "$command" = "" ]; then
            break
        fi
        echo "Ejecutando: $command"
        eval "$command"
        echo ""
        echo "¿Deseas ejecutar otro comando? (o presiona Enter para continuar)"
    done
}

# Función para pausar y esperar
function pause() {
    echo ""
    read -rp "✅ Presiona [Enter] para continuar con la siguiente tarea..."
    echo ""
    echo "--------------------------------------------------------"
    echo ""
}

# Función para limpiar el namespace de prueba
function cleanup() {
    echo "Limpiando el namespace '$NAMESPACE' para empezar el examen..."
    kubectl delete ns "$NAMESPACE" --ignore-not-found=true 2>/dev/null
    kubectl create ns "$NAMESPACE"
    echo "Ambiente limpio. ¡Comenzamos la cuenta regresiva!"
    echo "========================================================"
}

# --- Inicio del Examen ---

# Mostrar información del examen
echo ""
echo "🚀 ===== SIMULADOR DE EXAMEN KUBERNETES ====="
echo ""
echo "📋 INFORMACIÓN DEL EXAMEN:"
echo "- Duración estimada: ${EXAMEN_DURACION_MIN} minutos"
echo "- Puntuación máxima: ${MAX_PUNTOS} puntos"
echo ""
echo "📊 SISTEMA DE PUNTUACIÓN:"
echo "- 90-100%: 🎉 ¡Excelente trabajo! Has aprobado con honores."
echo "- 70-89%:  👍 ¡Buen trabajo! Has aprobado el examen."
echo "- 50-69%:  🤔 Aprobado, pero hay margen de mejora."
echo "- 0-49%:   📚 Necesitas más práctica. Te recomendamos repasar los conceptos fundamentales."
echo ""
echo "📝 TAREAS Y PUNTUACIÓN:"
echo "1. Configuración y Despliegue (3 puntos)"
echo "2. Exponer Aplicación (4 puntos)"
echo "3. Escalado y Logs (4 puntos)"
echo "4. Persistencia de Datos (4 puntos)"
echo "5. Gestión de Recursos (5 puntos)"
echo "6. Limpieza (5 puntos)"
echo ""
echo "⚠️  El examen comenzará en 5 segundos..."
sleep 5
clear

cleanup

echo "🚀 ¡INICIO DEL EXAMEN PRÁCTICO DE SIMULACIÓN DE KUBERNETES! 🚀"
echo "Tienes $EXAMEN_DURACION_MIN minutos para completar las 6 tareas."
pause

# =========================================================================
# TAREA 1: Configuración y Despliegue (3 Puntos)
# OBJETIVO: Crea un Deployment llamado 'api-app' con la imagen 'nginx:latest' y 3 réplicas en el namespace 'prod'.
# =========================================================================

RELOJ_ACTUAL=$(($(date +%s) - $RELOJ_INICIO))
echo "⏰ Tiempo transcurrido: $(($RELOJ_ACTUAL / 60)) minutos y $(($RELOJ_ACTUAL % 60)) segundos."
echo ">>> INICIA TAREA 1 (Deployment) <<<"
echo "Comando a usar (ejemplo): kubectl create deployment..."

# Permitir al usuario ejecutar comandos
read_command "📌 TAREA 1: Crea un Deployment llamado 'api-app' con la imagen 'nginx:latest' y 3 réplicas en el namespace 'prod'"

echo ""
echo "--- VERIFICACIÓN DE LA TAREA 1 ---"
# Verificar si el despliegue existe y tiene 3 réplicas
verificar_tarea "Tarea 1" "kubectl get deployment $DEPLOYMENT_NAME -n $NAMESPACE -o jsonpath='{.spec.replicas}' | grep -q '3' && \
    kubectl get deployment $DEPLOYMENT_NAME -n $NAMESPACE -o jsonpath='{.spec.template.spec.containers[0].image}' | grep -q 'nginx:latest'" 3
pause

# =========================================================================
# TAREA 2: Networking (4 Puntos)
# OBJETIVO: Expón el Deployment 'api-app' usando un Service de tipo NodePort en el namespace 'prod'.
# =========================================================================

RELOJ_ACTUAL=$(($(date +%s) - $RELOJ_INICIO))
echo "⏰ Tiempo transcurrido: $(($RELOJ_ACTUAL / 60)) minutos y $(($RELOJ_ACTUAL % 60)) segundos."
echo ">>> INICIA TAREA 2 (Service NodePort) <<<"
echo "Comando a usar (ejemplo): kubectl expose deployment..."

# Permitir al usuario ejecutar comandos
read_command "📌 TAREA 2: Expón el Deployment 'api-app' usando un Service de tipo NodePort en el namespace 'prod'"

echo ""
echo "--- VERIFICACIÓN DE LA TAREA 2 ---"
# Verificar si el servicio NodePort existe
verificar_tarea "Tarea 2" "kubectl get svc -n $NAMESPACE -o jsonpath='{.items[?(@.spec.type=="NodePort")].metadata.name}' | grep -q ." 4
pause

# =========================================================================
# TAREA 3: Escalado y Troubleshooting (4 Puntos)
# OBJETIVO: Escala 'api-app' de 3 a 7 réplicas usando un comando imperativo. Luego, muestra los logs de uno de los Pods.
# =========================================================================

RELOJ_ACTUAL=$(($(date +%s) - $RELOJ_INICIO))
echo "⏰ Tiempo transcurrido: $(($RELOJ_ACTUAL / 60)) minutos y $(($RELOJ_ACTUAL % 60)) segundos."
echo ">>> INICIA TAREA 3 (Escalado y Logs) <<<"
echo "1. Escalar (ejemplo): kubectl scale deployment..."
echo "2. Mostrar Logs (ejemplo): kubectl logs <nombre-pod>..."

# Permitir al usuario ejecutar comandos
echo "📌 TAREA 3: Escala 'api-app' de 3 a 7 réplicas usando un comando imperativo. Luego, muestra los logs de uno de los Pods."
read_command "1. Escala el Deployment a 7 réplicas"
read_command "2. Muestra los logs de uno de los Pods"

echo ""
echo "--- VERIFICACIÓN DE LA TAREA 3 ---"
# Verificar si el despliegue tiene 7 réplicas
verificar_tarea "Tarea 3" "[ \"$(kubectl get deploy $DEPLOYMENT_NAME -n $NAMESPACE -o jsonpath='{.spec.replicas}' 2>/dev/null)\" = \"7\" ]" 4

# Mostrar información adicional
POD_NAME=$(kubectl get pods -n "$NAMESPACE" -l app=$DEPLOYMENT_NAME -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ ! -z "$POD_NAME" ]; then
    echo ""
    echo "📝 Logs del Pod $POD_NAME (últimas 3 líneas):"
    kubectl logs "$POD_NAME" -n "$NAMESPACE" --tail=3
fi
pause

# =========================================================================
# TAREA 4: Persistencia de Datos (PVC) (4 Puntos)
# OBJETIVO: Crea un PVC llamado 'data-claim' que solicite 2Gi con accessMode ReadWriteOnce.
# =========================================================================

RELOJ_ACTUAL=$(($(date +%s) - $RELOJ_INICIO))
echo "⏰ Tiempo transcurrido: $(($RELOJ_ACTUAL / 60)) minutos y $(($RELOJ_ACTUAL % 60)) segundos."
echo ">>> INICIA TAREA 4 (PVC) <<<"
echo "Debes crear un archivo YAML y aplicarlo (kubectl apply -f...). Nombre del PVC: $PVC_NAME"

# Permitir al usuario ejecutar comandos
read_command "📌 TAREA 4: Crea un PVC llamado 'data-claim' que solicite 2Gi con accessMode ReadWriteOnce"

echo ""
echo "--- VERIFICACIÓN DE LA TAREA 4 ---"
# Verificar si el PVC existe y tiene la configuración correcta
verificar_tarea "Tarea 4" "kubectl get pvc $PVC_NAME -n $NAMESPACE -o jsonpath='{.spec.resources.requests.storage}' | grep -q '2Gi' && \
    kubectl get pvc $PVC_NAME -n $NAMESPACE -o jsonpath='{.spec.accessModes[0]}' | grep -q 'ReadWriteOnce'" 4

# Mostrar información adicional
echo ""
echo "📝 Detalles del PVC:"
kubectl get pvc $PVC_NAME -n $NAMESPACE -o yaml | grep -E 'accessModes:|storage:'
pause

# =========================================================================
# TAREA 5: Límites de Recursos (ResourceQuota) (5 Puntos)
# OBJETIVO: Crea un ResourceQuota llamado 'team-quota' en el namespace 'prod' que limite el total de Pods a 10 y la CPU total a 2 cores.
# =========================================================================

RELOJ_ACTUAL=$(($(date +%s) - $RELOJ_INICIO))
echo "⏰ Tiempo transcurrido: $(($RELOJ_ACTUAL / 60)) minutos y $(($RELOJ_ACTUAL % 60)) segundos."
echo ">>> INICIA TAREA 5 (ResourceQuota) <<<"
echo "Debes crear un archivo YAML y aplicarlo. Nombre de la cuota: $RESOURCE_QUOTA_NAME"

# Permitir al usuario ejecutar comandos
read_command "📌 TAREA 5: Crea un ResourceQuota llamado 'team-quota' en el namespace 'prod' que limite el total de Pods a 10 y la CPU total a 2 cores"

echo ""
echo "--- VERIFICACIÓN DE LA TAREA 5 ---"
# Verificar si el ResourceQuota existe y tiene la configuración correcta
verificar_tarea "Tarea 5" "[ \"$(kubectl get resourcequota $RESOURCE_QUOTA_NAME -n $NAMESPACE -o jsonpath='{.spec.hard.pods}' 2>/dev/null)\" = \"10\" ] && \
    [ \"$(kubectl get resourcequota $RESOURCE_QUOTA_NAME -n $NAMESPACE -o jsonpath='{.spec.hard.requests\.cpu}' 2>/dev/null)\" = \"2\" ]" 5

# Mostrar información adicional
echo ""
echo "📝 Detalles del ResourceQuota:"
kubectl describe resourcequota "$RESOURCE_QUOTA_NAME" -n "$NAMESPACE"
pause

# =========================================================================
# TAREA 6: Limpieza Final (3 Puntos)
# OBJETIVO: Elimina el namespace 'prod' y todos los recursos creados.
# =========================================================================

RELOJ_ACTUAL=$(($(date +%s) - $RELOJ_INICIO))
echo "⏰ Tiempo transcurrido: $(($RELOJ_ACTUAL / 60)) minutos y $(($RELOJ_ACTUAL % 60)) segundos."
echo ">>> INICIA TAREA 6 (Limpieza) <<<"
echo "Comando a usar: kubectl delete ns..."

# Permitir al usuario ejecutar comandos
read_command "📌 TAREA 6: Elimina el namespace 'prod' y todos los recursos creados"

echo ""
echo "--- VERIFICACIÓN DE LA TAREA 6 ---"
# Verificar si el namespace fue eliminado
verificar_tarea "Tarea 6" "! kubectl get ns $NAMESPACE &>/dev/null" 5

# Mostrar información adicional
if kubectl get ns $NAMESPACE &>/dev/null; then
    echo ""
    echo "⚠️  El namespace $NAMESPACE aún existe."
else
    echo ""
    echo "✅ El namespace $NAMESPACE ha sido eliminado correctamente."
fi
pause

# --- Fin del Examen ---
RELOJ_FINAL=$(($(date +%s) - $RELOJ_INICIO))
echo ""
echo "✅ ¡EXAMEN DE SIMULACIÓN FINALIZADO! ✅"
echo "Tiempo Total Empleado: $(($RELOJ_FINAL / 60)) minutos y $(($RELOJ_FINAL % 60)) segundos."
echo ""

# Mostrar resumen detallado
echo "📋 GENERANDO RESUMEN DE RESULTADOS..."
echo ""
mostrar_resumen

echo ""
echo "¡Gracias por completar el simulador de examen de Kubernetes!"
echo "Revisa los resultados anteriores y el archivo generado para evaluar tu rendimiento."
echo "¡Sigue practicando! 🚀"