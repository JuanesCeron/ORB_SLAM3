#!/bin/bash
echo "=== Verificación de instalación ORB-SLAM3 ==="
echo

cd ~/dev_slam/extras/ORB_SLAM3

echo "1. Verificando estructura de archivos:"
echo "- Librerías en lib/:"
ls -la lib/ | grep -E "\.(so|a)$" || echo "  ❌ No se encontraron librerías"

echo "- Ejecutables principales:"
for exe in Examples/Monocular/mono_euroc Examples/Stereo/stereo_euroc Examples/RGB-D/rgbd_tum; do
    if [ -f "$exe" ] && [ -x "$exe" ]; then
        echo "  ✅ $exe"
    else
        echo "  ❌ $exe"
    fi
done

echo "- Vocabulario:"
if [ -f "Vocabulary/ORBvoc.txt" ]; then
    size=$(du -h Vocabulary/ORBvoc.txt | cut -f1)
    echo "  ✅ ORBvoc.txt ($size)"
else
    echo "  ❌ ORBvoc.txt no encontrado"
fi

echo
echo "2. Verificando dependencias:"
echo "- OpenCV:" $(pkg-config --modversion opencv4 2>/dev/null || echo "❌ No encontrado")
echo "- Eigen:" $(find /usr/include -name "Eigen" -type d 2>/dev/null | head -1 | sed 's/.*\/Eigen/✅ Encontrado/' || echo "❌ No encontrado")
echo "- Pangolin:" $(find /usr/local -name "*pangolin*" 2>/dev/null | head -1 | sed 's/.*/✅ Encontrado/' || echo "❌ No encontrado")

echo
echo "3. Verificando enlaces de librerías:"
if [ -f "lib/libORB_SLAM3.so" ]; then
    missing_libs=$(ldd lib/libORB_SLAM3.so | grep "not found" | wc -l)
    if [ $missing_libs -eq 0 ]; then
        echo "  ✅ Todas las librerías enlazadas correctamente"
    else
        echo "  ❌ $missing_libs librerías faltantes:"
        ldd lib/libORB_SLAM3.so | grep "not found"
    fi
else
    echo "  ❌ libORB_SLAM3.so no encontrada"
fi

echo
echo "4. Prueba de ejecutable:"
if ./Examples/Monocular/mono_euroc 2>&1 | grep -q "Usage:"; then
    echo "  ✅ Ejecutable funciona correctamente"
else
    echo "  ❌ Error al ejecutar ejemplo"
fi

echo
echo "=== Fin de verificación ==="
