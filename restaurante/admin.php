<?php
session_start();
include('includes/conexion.php');

// Validar rol
if(!isset($_SESSION['rol']) || $_SESSION['rol'] != 'admin'){
    header('Location: login.php');
    exit();
}

// Manejo de marcar pedido como pagado
if(isset($_POST['pagar_pedido'])){
    $pedido_id = $_POST['pedido_id'];
    $metodo_pago = $_POST['metodo_pago'];
    
    // Obtener el total del pedido
    $stmt = $conn->prepare("SELECT total FROM pedidos WHERE id=?");
    $stmt->bind_param("i", $pedido_id);
    $stmt->execute();
    $result = $stmt->get_result();
    $pedido = $result->fetch_assoc();
    $stmt->close();
    
    if($pedido){
        // Verificar si ya existe una venta para este pedido
        $stmt = $conn->prepare("SELECT id FROM ventas WHERE pedido_id=?");
        $stmt->bind_param("i", $pedido_id);
        $stmt->execute();
        $result_venta = $stmt->get_result();
        $stmt->close();
        
        if($result_venta->num_rows === 0){
            // Solo insertar si no existe
            $stmt = $conn->prepare("INSERT INTO ventas (pedido_id, total, metodo_pago, fecha) VALUES (?, ?, ?, NOW())");
            $stmt->bind_param("ids", $pedido_id, $pedido['total'], $metodo_pago);
            $stmt->execute();
            $stmt->close();
        }
        
        // Actualizar estado del pedido
        $stmt = $conn->prepare("UPDATE pedidos SET estado='pagado' WHERE id=?");
        $stmt->bind_param("i", $pedido_id);
        $stmt->execute();
        $stmt->close();
        
        $mensaje = "Pedido #$pedido_id marcado como pagado con $metodo_pago.";
    }
}

// Obtener mesas desde el archivo de configuración
$config_file = 'includes/mesas_config.php';
if(file_exists($config_file)) {
    $mesas = include($config_file);
} else {
    // Mesas por defecto si no existe el archivo
    $mesas = ['Mesa 1','Mesa 2','Mesa 3','Mesa 4','Mesa 5','Mesa 6'];
}

// Obtener mesas con pedidos pendientes y sus meseros encargados
$res_ocupadas = $conn->query("SELECT DISTINCT mesa, mesero_nombre FROM pedidos WHERE estado='pendiente'");
$ocupadas = [];
while($row = $res_ocupadas->fetch_assoc()){
    $ocupadas[$row['mesa']] = $row['mesero_nombre'];
}

// Obtener todas las mesas con pedidos (para tabla), ordenadas por fecha DESC (más reciente primero)
// CAMBIO: Ordenar por p.fecha_hora DESC para mostrar los más recientes primero
$res_pedidos = $conn->query("
    SELECT p.id AS pedido_id, p.mesa, p.total, p.estado, p.fecha_hora,
           p.mesero_nombre,
           MAX(v.metodo_pago) AS metodo_pago
    FROM pedidos p
    LEFT JOIN ventas v ON p.id = v.pedido_id
    GROUP BY p.id
    ORDER BY p.fecha_hora DESC
");

$pedidos = [];
while($row = $res_pedidos->fetch_assoc()){
    $pedidos[] = $row;
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin - Panel de Control</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
        }

        .header {
            background: white;
            padding: 25px 30px;
            border-radius: 15px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.2);
            margin-bottom: 25px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
        }

        .header h1 {
            color: #667eea;
            font-size: 28px;
        }

        .nav-buttons {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .btn-nav {
            padding: 12px 20px;
            border: none;
            border-radius: 10px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            color: white;
            transition: all 0.3s;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }

        .btn-usuarios {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }

        .btn-productos {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
        }

        .btn-mesas {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
        }

        .btn-ventas {
            background: linear-gradient(135deg, #56ab2f 0%, #a8e063 100%);
        }

        .btn-logout {
            background: linear-gradient(135deg, #eb3349 0%, #f45c43 100%);
        }

        .btn-nav:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 12px rgba(0,0,0,0.2);
        }

        .alert-success {
            background-color: #d4edda;
            color: #155724;
            padding: 15px 20px;
            border-radius: 10px;
            border-left: 4px solid #28a745;
            margin-bottom: 20px;
            animation: slideDown 0.5s ease;
        }

        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .section {
            background: white;
            padding: 25px;
            border-radius: 15px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.2);
            margin-bottom: 25px;
        }

        .section h3 {
            color: #667eea;
            margin-bottom: 20px;
            font-size: 22px;
            border-bottom: 3px solid #667eea;
            padding-bottom: 10px;
        }

        .mesas-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 15px;
        }

        .mesa {
            padding: 20px;
            border-radius: 12px;
            color: white;
            font-weight: 600;
            text-align: center;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            font-size: 16px;
        }

        .disponible {
            background: linear-gradient(135deg, #56ab2f 0%, #a8e063 100%);
        }

        .ocupada {
            background: linear-gradient(135deg, #eb3349 0%, #f45c43 100%);
        }

        .mesa-mesero {
            font-size: 12px;
            opacity: 0.9;
            margin-top: 8px;
            background: rgba(255,255,255,0.3);
            padding: 4px 8px;
            border-radius: 10px;
            display: inline-block;
        }

        /* Filtros de pedidos */
        .filtros-pedidos {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
            flex-wrap: wrap;
        }

        .btn-filtro {
            padding: 12px 25px;
            border: 3px solid #e0e0e0;
            background: white;
            color: #666;
            border-radius: 10px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            font-size: 15px;
        }

        .btn-filtro:hover {
            border-color: #667eea;
            transform: translateY(-2px);
        }

        .btn-filtro.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: #667eea;
            transform: scale(1.05);
        }

        .table-container {
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
        }

        th {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 15px;
            text-align: left;
            font-weight: 600;
        }

        td {
            padding: 12px 15px;
            border-bottom: 1px solid #e0e0e0;
        }

        tr:hover {
            background-color: #f8f9fa;
        }

        tr.fila-pendiente {
            background-color: rgba(255, 243, 205, 0.3);
        }

        tr.fila-pagado {
            background-color: rgba(212, 237, 218, 0.3);
        }

        .btn-action {
            padding: 8px 15px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            font-size: 13px;
            margin: 2px;
            transition: all 0.3s;
            text-decoration: none;
            display: inline-block;
        }

        .btn-pagar {
            background: linear-gradient(135deg, #56ab2f 0%, #a8e063 100%);
            color: white;
        }

        .btn-detalle {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            color: white;
        }

        .btn-ticket {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
        }

        .btn-action:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0,0,0,0.2);
        }

        .badge {
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }

        .badge-pendiente {
            background-color: #ffc107;
            color: #333;
        }

        .badge-pagado {
            background-color: #28a745;
            color: white;
        }

        .mesero-tag {
            display: inline-block;
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 600;
        }

        /* Modal */
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.6);
            animation: fadeIn 0.3s;
        }

        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        .modal-content {
            background-color: white;
            margin: 10% auto;
            padding: 0;
            border-radius: 15px;
            width: 90%;
            max-width: 450px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.3);
            animation: slideUp 0.3s;
        }

        @keyframes slideUp {
            from {
                transform: translateY(50px);
                opacity: 0;
            }
            to {
                transform: translateY(0);
                opacity: 1;
            }
        }

        .modal-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 25px;
            border-radius: 15px 15px 0 0;
            font-size: 20px;
            font-weight: 600;
        }

        .modal-body {
            padding: 30px;
        }

        .modal-info {
            text-align: center;
            margin-bottom: 25px;
            font-size: 16px;
            color: #666;
        }

        .metodo-pago {
            display: flex;
            gap: 15px;
            margin: 25px 0;
        }

        .metodo-btn {
            flex: 1;
            padding: 25px;
            border: 3px solid #e0e0e0;
            border-radius: 12px;
            background-color: white;
            cursor: pointer;
            text-align: center;
            transition: all 0.3s;
        }

        .metodo-btn:hover {
            border-color: #667eea;
            transform: translateY(-3px);
            box-shadow: 0 6px 15px rgba(102, 126, 234, 0.3);
        }

        .metodo-btn.selected {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: #667eea;
            transform: scale(1.05);
        }

        .metodo-icon {
            font-size: 50px;
            margin-bottom: 12px;
        }

        .metodo-label {
            font-size: 16px;
            font-weight: 600;
        }

        .modal-buttons {
            display: flex;
            gap: 12px;
            margin-top: 25px;
        }

        .modal-buttons button {
            flex: 1;
            padding: 15px;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            font-size: 16px;
            font-weight: 600;
            transition: all 0.3s;
        }

        .btn-confirmar {
            background: linear-gradient(135deg, #56ab2f 0%, #a8e063 100%);
            color: white;
        }

        .btn-confirmar:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(86, 171, 47, 0.4);
        }

        .btn-confirmar:disabled {
            background: #ccc;
            cursor: not-allowed;
            transform: none;
        }

        .btn-cancelar {
            background: linear-gradient(135deg, #eb3349 0%, #f45c43 100%);
            color: white;
        }

        .btn-cancelar:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(235, 51, 73, 0.4);
        }

        .no-pedidos {
            text-align: center;
            padding: 40px;
            color: #666;
            font-size: 18px;
        }

        .contador-filtro {
            display: inline-block;
            background: rgba(255,255,255,0.3);
            padding: 2px 8px;
            border-radius: 10px;
            margin-left: 8px;
            font-size: 13px;
        }

        @media (max-width: 768px) {
            .header {
                flex-direction: column;
                text-align: center;
            }

            .nav-buttons {
                width: 100%;
                justify-content: center;
            }

            .table-container {
                font-size: 14px;
            }

            th, td {
                padding: 10px 8px;
            }

            .metodo-pago {
                flex-direction: column;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🎯 Panel de Administración</h1>
            <div class="nav-buttons">
                <a href="usuarios.php" class="btn-nav btn-usuarios">👥 Usuarios</a>
                <a href="productos.php" class="btn-nav btn-productos">🍽️ Productos</a>
                <a href="mesas.php" class="btn-nav btn-mesas">🪑 Mesas</a>
                <a href="ventas.php" class="btn-nav btn-ventas">💰 Ventas</a>
                <a href="logout.php" class="btn-nav btn-logout">🚪 Salir</a>
            </div>
        </div>

        <?php if(isset($mensaje)): ?>
            <div class="alert-success">
                ✅ <?php echo $mensaje; ?>
            </div>
        <?php endif; ?>

        <div class="section">
            <h3>🪑 Estado de Mesas</h3>
            <div class="mesas-grid">
                <?php foreach($mesas as $m): 
                    $esta_ocupada = isset($ocupadas[$m]);
                    $estado = $esta_ocupada ? 'ocupada' : 'disponible';
                ?>
                    <div class="mesa <?php echo $estado; ?>">
                        <?php echo $m; ?>
                        <?php if($esta_ocupada): ?>
                            <div class="mesa-mesero">
                                👤 <?php echo htmlspecialchars($ocupadas[$m]); ?>
                            </div>
                        <?php endif; ?>
                    </div>
                <?php endforeach; ?>
            </div>
        </div>

        <div class="section">
            <h3>📋 Pedidos Registrados</h3>
            
            <!-- Filtros -->
            <div class="filtros-pedidos">
                <button class="btn-filtro active" onclick="filtrarPedidos('todos')" id="btn-todos">
                    📊 Todos
                    <span class="contador-filtro" id="count-todos"><?php echo count($pedidos); ?></span>
                </button>
                <button class="btn-filtro" onclick="filtrarPedidos('pendiente')" id="btn-pendiente">
                    ⏳ Pendientes
                    <span class="contador-filtro" id="count-pendiente">
                        <?php echo count(array_filter($pedidos, function($p){ return $p['estado']=='pendiente'; })); ?>
                    </span>
                </button>
                <button class="btn-filtro" onclick="filtrarPedidos('pagado')" id="btn-pagado">
                    ✅ Pagados
                    <span class="contador-filtro" id="count-pagado">
                        <?php echo count(array_filter($pedidos, function($p){ return $p['estado']=='pagado'; })); ?>
                    </span>
                </button>
            </div>

            <?php if(count($pedidos) == 0): ?>
                <div class="no-pedidos">
                    📋 No hay pedidos registrados
                </div>
            <?php else: ?>
                <div class="table-container">
                    <table>
                        <thead>
                            <tr>
                                <th>Mesa</th>
                                <th>Mesero Encargado</th>
                                <th>Pedido ID</th>
                                <th>Total</th>
                                <th>Estado</th>
                                <th>Método de Pago</th>
                                <th>Fecha/Hora</th>
                                <th>Acciones</th>
                            </tr>
                        </thead>
                        <tbody id="tabla-pedidos">
                            <?php foreach($pedidos as $pedido): ?>
                                <tr class="fila-pedido fila-<?php echo $pedido['estado']; ?>" data-estado="<?php echo $pedido['estado']; ?>">
                                    <td><strong><?php echo $pedido['mesa']; ?></strong></td>
                                    <td>
                                        <span class="mesero-tag">
                                            👤 <?php echo htmlspecialchars($pedido['mesero_nombre'] ?? 'Sin asignar'); ?>
                                        </span>
                                    </td>
                                    <td>#<?php echo $pedido['pedido_id']; ?></td>
                                    <td><strong>$<?php echo number_format($pedido['total'],2); ?></strong></td>
                                    <td>
                                        <span class="badge badge-<?php echo $pedido['estado']; ?>">
                                            <?php echo $pedido['estado']=='pendiente' ? '⏳ Pendiente' : '✅ Pagado'; ?>
                                        </span>
                                    </td>
                                    <td><?php echo $pedido['metodo_pago'] ? ucfirst($pedido['metodo_pago']) : '-'; ?></td>
                                    <td><?php echo date('d/m/Y H:i', strtotime($pedido['fecha_hora'])); ?></td>
                                    <td>
                                        <?php if($pedido['estado']=='pendiente'): ?>
                                            <button class="btn-action btn-pagar" onclick="abrirModalPago(<?php echo $pedido['pedido_id']; ?>, <?php echo $pedido['total']; ?>)">
                                                💰 Pagar
                                            </button>
                                        <?php endif; ?>
                                        <a href="admin_detalle.php?pedido_id=<?php echo $pedido['pedido_id']; ?>" class="btn-action btn-detalle">
                                            👁️ Detalle
                                        </a>
                                        <?php if($pedido['estado']=='pagado'): ?>
                                            <a href="ticket.php?pedido_id=<?php echo $pedido['pedido_id']; ?>" class="btn-action btn-ticket" target="_blank">
                                                🎟️ Ticket
                                            </a>
                                        <?php endif; ?>
                                    </td>
                                </tr>
                            <?php endforeach; ?>
                        </tbody>
                    </table>
                </div>
            <?php endif; ?>
        </div>
    </div>

    <!-- Modal para seleccionar método de pago -->
    <div id="modalPago" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                💰 Seleccionar Método de Pago
            </div>
            <div class="modal-body">
                <div class="modal-info">
                    Pedido #<span id="pedidoIdModal"></span> - Total: <strong>$<span id="totalModal"></span></strong>
                </div>
                
                <form method="POST" id="formPago">
                    <input type="hidden" name="pedido_id" id="pedidoIdInput">
                    <input type="hidden" name="metodo_pago" id="metodoPagoInput">
                    
                    <div class="metodo-pago">
                        <div class="metodo-btn" onclick="seleccionarMetodo('efectivo')">
                            <div class="metodo-icon">💵</div>
                            <div class="metodo-label">Efectivo</div>
                        </div>
                        <div class="metodo-btn" onclick="seleccionarMetodo('tarjeta')">
                            <div class="metodo-icon">💳</div>
                            <div class="metodo-label">Tarjeta</div>
                        </div>
                    </div>

                    <div class="modal-buttons">
                        <button type="button" class="btn-cancelar" onclick="cerrarModal()">Cancelar</button>
                        <button type="submit" name="pagar_pedido" class="btn-confirmar" id="btnConfirmar" disabled>
                            Confirmar Pago
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script>
        let metodoSeleccionado = null;

        function abrirModalPago(pedidoId, total) {
            document.getElementById('pedidoIdModal').textContent = pedidoId;
            document.getElementById('totalModal').textContent = parseFloat(total).toFixed(2);
            document.getElementById('pedidoIdInput').value = pedidoId;
            document.getElementById('modalPago').style.display = 'block';
            metodoSeleccionado = null;
            document.getElementById('btnConfirmar').disabled = true;
            
            // Limpiar selección previa
            document.querySelectorAll('.metodo-btn').forEach(btn => {
                btn.classList.remove('selected');
            });
        }

        function cerrarModal() {
            document.getElementById('modalPago').style.display = 'none';
        }

        function seleccionarMetodo(metodo) {
            metodoSeleccionado = metodo;
            document.getElementById('metodoPagoInput').value = metodo;
            document.getElementById('btnConfirmar').disabled = false;
            
            // Actualizar visualización
            document.querySelectorAll('.metodo-btn').forEach(btn => {
                btn.classList.remove('selected');
            });
            event.currentTarget.classList.add('selected');
        }

        // Filtrar pedidos
        function filtrarPedidos(filtro) {
            const filas = document.querySelectorAll('.fila-pedido');
            const botones = document.querySelectorAll('.btn-filtro');
            
            // Actualizar botones activos
            botones.forEach(btn => btn.classList.remove('active'));
            document.getElementById('btn-' + filtro).classList.add('active');
            
            // Mostrar/ocultar filas
            filas.forEach(fila => {
                if(filtro === 'todos') {
                    fila.style.display = '';
                } else {
                    if(fila.dataset.estado === filtro) {
                        fila.style.display = '';
                    } else {
                        fila.style.display = 'none';
                    }
                }
            });
        }
    
        // Cerrar modal al hacer clic fuera
        window.onclick = function(event) {
            const modal = document.getElementById('modalPago');
            if (event.target == modal) {
                cerrarModal();
            }
        }

        // Auto-refresh cada 30 segundos
        setTimeout(function(){
            location.reload();
        }, 30000);      
    </script>
</body>
</html>   