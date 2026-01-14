import 'package:flutter/material.dart';
import 'package:graphview/GraphView.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:vector_math/vector_math_64.dart' show Vector3; 
import '../../../core/theme/app_colors.dart'; // Asegúrate de importar tus colores
import '../../../data/models/project_model.dart';
import '../../../logic/project_provider.dart';

class ConstellationScreen extends StatefulWidget {
  final String projectId;
  const ConstellationScreen({super.key, required this.projectId});

  @override
  State<ConstellationScreen> createState() => _ConstellationScreenState();
}

class _ConstellationScreenState extends State<ConstellationScreen> {
  final Graph graph = Graph();
  final Uuid uuid = const Uuid();
  final TransformationController transformationController = TransformationController();
  Node? _selectedNode;
  final BuchheimWalkerConfiguration _algorithmConfiguration = BuchheimWalkerConfiguration();

  @override
  void initState() {
    super.initState();
    _algorithmConfiguration
      ..siblingSeparation = (100)
      ..levelSeparation = (150)
      ..subtreeSeparation = (150)
      ..orientation = (BuchheimWalkerConfiguration.ORIENTATION_TOP_BOTTOM);
    _loadGraph();
  }

  void _loadGraph() {
    final project = context.read<ProjectProvider>().projects.firstWhere((p) => p.id == widget.projectId);
    
    final nodeMap = <String, Node>{};
    for (var nodeModel in project.mindMapNodes) {
      final node = Node.Id(nodeModel.id);
      node.position = Offset(nodeModel.dx, nodeModel.dy);
      nodeMap[nodeModel.id] = node;
      graph.addNode(node);
    }
    for (var edgeModel in project.mindMapEdges) {
      final fromNode = nodeMap[edgeModel.fromNodeId];
      final toNode = nodeMap[edgeModel.toNodeId];
      if (fromNode != null && toNode != null) {
        graph.addEdge(fromNode, toNode, paint: Paint()..color = Colors.grey..strokeWidth = 2);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamParchment, // Fondo temático
      appBar: AppBar(
        title: const Text('Constelación de la Saga'),
        // El botón de guardar se mantiene por seguridad, aunque guardamos en cada acción
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveMindMap, tooltip: "Forzar Guardado"),
        ],
      ),
      body: InteractiveViewer(
        transformationController: transformationController,
        constrained: false, boundaryMargin: const EdgeInsets.all(1000),
        minScale: 0.05, maxScale: 2.0,
        child: GraphView(
          graph: graph,
          algorithm: BuchheimWalkerAlgorithm(_algorithmConfiguration, TreeEdgeRenderer(_algorithmConfiguration)),
          builder: (Node node) {
            final project = context.read<ProjectProvider>().projects.firstWhere((p) => p.id == widget.projectId);
            final nodeModel = project.mindMapNodes.firstWhere((m) => m.id == (node.key?.value as String), orElse: () => MindMapNodeModel(id: '', label: 'Error', dx: 0, dy: 0));
            return _buildNodeWidget(node, nodeModel);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.brownLeather,
        foregroundColor: AppColors.goldAccent,
        onPressed: _showAddNodeDialog, // ¡CAMBIO! Ahora abre un diálogo primero
        child: const Icon(Icons.add),
      ),
    );
  }
  
  Widget _buildNodeWidget(Node node, MindMapNodeModel nodeModel) {
    final isSelected = _selectedNode == node;
    return GestureDetector(
      onTap: () => _handleNodeTap(node),
      onLongPress: () => _editNodeDialog(nodeModel), // Editar/Borrar al mantener pulsado
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[100] : AppColors.goldAccent.withAlpha(200),
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? Colors.blue : AppColors.brownLeather, 
            width: isSelected ? 3 : 2
          ),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4, offset: const Offset(2, 2))],
        ),
        child: Center(
          child: Text(
            nodeModel.label, 
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      ),
    );
  }

  void _handleNodeTap(Node node) {
    setState(() {
      if (_selectedNode == node) {
        _selectedNode = null;
      } else {
        _selectedNode = node;
      }
    });
  }

  // --- 1. AÑADIR NODO CON DIÁLOGO ---
  
  void _showAddNodeDialog() {
    final textController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamParchment,
        title: const Text("Nueva Estrella", style: TextStyle(color: AppColors.brownLeather)),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(hintText: "Nombre de la idea..."),
          onSubmitted: (_) {
             if (textController.text.isNotEmpty) {
                Navigator.pop(ctx);
                _performAddNode(textController.text);
             }
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.brownLeather, foregroundColor: AppColors.goldAccent),
            onPressed: () {
              if (textController.text.isNotEmpty) {
                Navigator.pop(ctx);
                _performAddNode(textController.text);
              }
            },
            child: const Text("CREAR"),
          ),
        ],
      ),
    );
  }

  void _performAddNode(String label) {
    final provider = context.read<ProjectProvider>();
    final project = provider.projects.firstWhere((p) => p.id == widget.projectId);

    // CASO 1: Es el primer nodo (Raíz)
    if (project.mindMapNodes.isEmpty) {
      _createNodeInProvider(null, label);
      return;
    }

    // CASO 2: Ya existen nodos. Necesitamos un padre.
    Node? parentNode = _selectedNode;

    // Si no he seleccionado ninguno manualmente, busco el nodo raíz
    if (parentNode == null && project.mindMapNodes.isNotEmpty) {
      final rootId = project.mindMapNodes.first.id;
      try {
        parentNode = graph.nodes.firstWhere((n) => (n.key?.value as String) == rootId);
      } catch (e) {
        if (graph.nodes.isNotEmpty) parentNode = graph.nodes.first;
      }
    }

    if (parentNode != null) {
      _createNodeInProvider(parentNode, label);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error: No se encontró un nodo padre para conectar.")));
    }
  }

  void _createNodeInProvider(Node? parentNode, String label) {
    final newNodeId = uuid.v4();
    final newNodeModel = MindMapNodeModel(id: newNodeId, label: label, dx: 0, dy: 0);
    
    final provider = context.read<ProjectProvider>();
    final project = provider.projects.firstWhere((p) => p.id == widget.projectId);
    
    final updatedNodes = List<MindMapNodeModel>.from(project.mindMapNodes)..add(newNodeModel);
    final updatedEdges = List<MindMapEdgeModel>.from(project.mindMapEdges);
    
    if (parentNode != null) {
      final parentId = parentNode.key!.value as String;
      updatedEdges.add(MindMapEdgeModel(fromNodeId: parentId, toNodeId: newNodeId));
      
      final newNode = Node.Id(newNodeId);
      graph.addNode(newNode);
      graph.addEdge(parentNode, newNode, paint: Paint()..color = Colors.grey..strokeWidth = 2);
    } else {
      graph.addNode(Node.Id(newNodeId));
    }

    provider.updateMindMap(widget.projectId, nodes: updatedNodes, edges: updatedEdges);
    setState(() {});
  }

  // --- 2. EDITAR Y 3. BORRAR NODO ---

  void _editNodeDialog(MindMapNodeModel nodeToEdit) {
    final textController = TextEditingController(text: nodeToEdit.label);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamParchment,
        title: const Text("Editar Estrella", style: TextStyle(color: AppColors.brownLeather)),
        content: TextField(
          controller: textController, 
          autofocus: true
        ),
        actions: [
          // BOTÓN DE BORRAR
          TextButton.icon(
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text("Eliminar", style: TextStyle(color: Colors.red)),
            onPressed: () {
              Navigator.pop(ctx);
              _deleteNode(nodeToEdit.id);
            },
          ),
          // ESPACIADOR
          const SizedBox(width: 20),
          // BOTÓN DE GUARDAR
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.brownLeather, foregroundColor: AppColors.goldAccent),
            onPressed: () {
              if (textController.text.isNotEmpty) {
                setState(() => nodeToEdit.label = textController.text);
                Navigator.pop(ctx);
                _saveMindMap();
              }
            },
            child: const Text("GUARDAR"),
          ),
        ],
      ),
    );
  }

  void _deleteNode(String nodeId) {
    final provider = context.read<ProjectProvider>();
    final project = provider.projects.firstWhere((p) => p.id == widget.projectId);

    // 1. Filtrar nodos: quitar el que coincida con nodeId
    final updatedNodes = project.mindMapNodes.where((n) => n.id != nodeId).toList();

    // 2. Filtrar aristas: quitar cualquiera que conecte CON o DESDE el nodo eliminado
    final updatedEdges = project.mindMapEdges.where((e) => e.fromNodeId != nodeId && e.toNodeId != nodeId).toList();

    // 3. Actualizar el grafo visual
    graph.removeNode(graph.getNodeUsingId(nodeId));

    // 4. Guardar cambios
    provider.updateMindMap(widget.projectId, nodes: updatedNodes, edges: updatedEdges);
    
    setState(() {
      _selectedNode = null; // Limpiar selección por si acaso
    });
    
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Estrella eliminada.')));
  }

  void _saveMindMap() {
    final provider = context.read<ProjectProvider>();
    final project = provider.projects.firstWhere((p) => p.id == widget.projectId);
    
    final updatedNodes = project.mindMapNodes.map((nodeModel) {
      final graphNode = graph.getNodeUsingId(nodeModel.id);
      if (graphNode != null) {
        nodeModel.dx = graphNode.x;
        nodeModel.dy = graphNode.y;
      }
      return nodeModel;
    }).toList();
    
    final updatedEdges = graph.edges.map((edge) => MindMapEdgeModel(
      fromNodeId: edge.source.key!.value as String,
      toNodeId: edge.destination.key!.value as String,
    )).toList();

    provider.updateMindMap(widget.projectId, nodes: updatedNodes, edges: updatedEdges);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Constelación guardada.')));
    }
  }
}