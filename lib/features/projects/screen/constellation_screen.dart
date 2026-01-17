import 'package:flutter/material.dart';
import 'package:graphview/GraphView.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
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
        graph.addEdge(fromNode, toNode, paint: Paint()..color = AppColors.stoneGrey..strokeWidth = 2);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      appBar: AppBar(
        title: const Text('Constelación de la Saga'),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveMindMap, tooltip: "Forzar Guardado"),
        ],
      ),
      body: InteractiveViewer(
        transformationController: transformationController,
        constrained: false,
        boundaryMargin: const EdgeInsets.all(1000),
        minScale: 0.05,
        maxScale: 2.0,
        child: GraphView(
          graph: graph,
          algorithm: BuchheimWalkerAlgorithm(_algorithmConfiguration, TreeEdgeRenderer(_algorithmConfiguration)),
          builder: (Node node) {
            final project = context.watch<ProjectProvider>().projects.firstWhere((p) => p.id == widget.projectId);
            final nodeModel = project.mindMapNodes.firstWhere(
              (m) => m.id == (node.key?.value as String),
              orElse: () => MindMapNodeModel(id: '', label: 'Error', dx: 0, dy: 0)
            );
            return _buildNodeWidget(node, nodeModel);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.brownLeather,
        foregroundColor: AppColors.goldAccent,
        onPressed: _showAddNodeDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
  
  Widget _buildNodeWidget(Node node, MindMapNodeModel nodeModel) {
    final isSelected = _selectedNode == node;
    const double maxNodeWidth = 150.0;
    const double nodePadding = 12.0;

    return GestureDetector(
      onTap: () => _handleNodeTap(node),
      onLongPress: () => _editNodeDialog(nodeModel),
      child: Container(
        constraints: const BoxConstraints(maxWidth: maxNodeWidth),
        padding: const EdgeInsets.all(nodePadding),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          // --- LÍNEA MODIFICADA ---
          color: isSelected ? Colors.blue[100] : AppColors.goldAccent, // Color dorado sólido
          border: Border.all(
            color: isSelected ? Colors.blueAccent : AppColors.brownLeather, 
            width: isSelected ? 3 : 2
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3), 
              blurRadius: 5, 
              offset: const Offset(2, 3)
            )
          ],
        ),
        child: Text(
          nodeModel.label, 
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold, 
            fontSize: 14,
            color: AppColors.brownLeather,
          ),
        ),
      ),
    );
  }

  // --- El resto del archivo permanece sin cambios ---

  void _handleNodeTap(Node node) {
    setState(() {
      _selectedNode = (_selectedNode == node) ? null : node;
    });
  }
  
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

    if (project.mindMapNodes.isEmpty) {
      _createNodeInProvider(null, label);
      return;
    }

    Node? parentNode = _selectedNode;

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
    
    final newNode = Node.Id(newNodeId);
    graph.addNode(newNode);

    if (parentNode != null) {
      final parentId = parentNode.key!.value as String;
      updatedEdges.add(MindMapEdgeModel(fromNodeId: parentId, toNodeId: newNodeId));
      graph.addEdge(parentNode, newNode, paint: Paint()..color = AppColors.stoneGrey..strokeWidth = 2);
    }

    provider.updateMindMap(widget.projectId, nodes: updatedNodes, edges: updatedEdges);
    setState(() {});
  }

  void _editNodeDialog(MindMapNodeModel nodeToEdit) {
    final textController = TextEditingController(text: nodeToEdit.label);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamParchment,
        title: const Text("Editar Estrella", style: TextStyle(color: AppColors.brownLeather)),
        content: TextField(
          controller: textController, 
          autofocus: true,
          decoration: const InputDecoration(labelText: "Nuevo nombre"),
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text("Eliminar", style: TextStyle(color: Colors.red)),
            onPressed: () {
              Navigator.pop(ctx);
              _deleteNode(nodeToEdit.id);
            },
          ),
          const Spacer(),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.brownLeather, foregroundColor: AppColors.goldAccent),
            onPressed: () {
              if (textController.text.isNotEmpty) {
                final provider = context.read<ProjectProvider>();
                final project = provider.projects.firstWhere((p) => p.id == widget.projectId);
                final nodeModelInProvider = project.mindMapNodes.firstWhere((n) => n.id == nodeToEdit.id);
                nodeModelInProvider.label = textController.text;

                Navigator.pop(ctx);
                _saveMindMap();
                setState(() {});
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

    final updatedNodes = project.mindMapNodes.where((n) => n.id != nodeId).toList();
    final updatedEdges = project.mindMapEdges.where((e) => e.fromNodeId != nodeId && e.toNodeId != nodeId).toList();

    final nodeToRemove = graph.getNodeUsingId(nodeId);
    if (nodeToRemove != null) {
      graph.removeNode(nodeToRemove);
    }
    
    provider.updateMindMap(widget.projectId, nodes: updatedNodes, edges: updatedEdges);
    
    setState(() {
      _selectedNode = null;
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
    
    provider.updateMindMap(widget.projectId, nodes: updatedNodes, edges: project.mindMapEdges);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Constelación guardada.')));
    }
  }
}