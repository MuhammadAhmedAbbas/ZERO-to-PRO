import 'package:ar_flutter_plugin_updated/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin_updated/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_updated/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_updated/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_updated/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_updated/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_updated/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_updated/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_updated/models/ar_node.dart';
import 'package:ar_flutter_plugin_updated/models/ar_hittest_result.dart'; // Added specific import
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import '../../modules/profile/profile_service.dart';

class ARTrainingScreen extends StatefulWidget {
  const ARTrainingScreen({super.key});

  @override
  State<ARTrainingScreen> createState() => _ARTrainingScreenState();
}

class _ARTrainingScreenState extends State<ARTrainingScreen> {
  ARSessionManager? arSessionManager;
  ARObjectManager? arObjectManager;
  ARAnchorManager? arAnchorManager;

  List<ARNode> nodes = [];
  List<ARAnchor> anchors = [];
  bool _isObjectPlaced = false;

  final ProfileService _profileService = ProfileService();

  // Instructions Logic
  final List<String> _instructions = [
    "Scan the floor until you see dotted planes.",
    "Tap on a detected plane to place the football.",
    "Step back and prepare to dribble.",
    "Follow the virtual arrows (simulated).",
    "Keep the ball close!",
    "Great job! Drill Complete."
  ];

  int _currentStep = 0;

  @override
  void dispose() {
    super.dispose();
    if (arSessionManager != null) {
      arSessionManager!.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AR Training Module'),
        backgroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetAR,
          )
        ],
      ),
      body: Stack(
        children: [
          ARView(
            onARViewCreated: onARViewCreated,
          ),
          // Instruction Overlay
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black87.withOpacity(0.8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.greenAccent, width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   Text(
                    "Step ${_currentStep + 1}/${_instructions.length}",
                    style: GoogleFonts.poppins(
                      color: Colors.greenAccent, 
                      fontWeight: FontWeight.bold,
                      fontSize: 14
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _instructions[_currentStep],
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white, 
                      fontSize: 18,
                      fontWeight: FontWeight.w500
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_currentStep == 0)
                    const LinearProgressIndicator(value: null, color: Colors.green),
                  
                  if (_currentStep >= 2 && _currentStep < _instructions.length - 1)
                     ElevatedButton(
                       onPressed: _nextInstruction,
                       style: ElevatedButton.styleFrom(
                         backgroundColor: Colors.green,
                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))
                       ),
                       child: const Text("Next Step")
                     ),

                   if (_currentStep == _instructions.length - 1)
                     ElevatedButton.icon(
                       onPressed: _finishDrill,
                       icon: const Icon(Icons.check_circle),
                       label: const Text("Finish Drill"),
                       style: ElevatedButton.styleFrom(
                         backgroundColor: Colors.blueAccent,
                       ),
                     )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void onARViewCreated(
      ARSessionManager sessionManager,
      ARObjectManager objectManager,
      ARAnchorManager anchorManager,
      ARLocationManager locationManager) {
    arSessionManager = sessionManager;
    arObjectManager = objectManager;
    arAnchorManager = anchorManager;

    arSessionManager!.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      customPlaneTexturePath: null,
      showWorldOrigin: false,
      handlePans: true,
      handleRotation: true,
    );

    arObjectManager!.onInitialize();

    arSessionManager!.onPlaneOrPointTap = onPlaneOrPointTapped;
  }

  Future<void> onPlaneOrPointTapped(List<ARHitTestResult> hitTestResults) async {
    if (_isObjectPlaced) return; // Only place one ball

    // We take the first hit test result that is a plane
    var singleHitTestResult = hitTestResults.firstWhere(
        (hitTestResult) => hitTestResult.type == ARHitTestResultType.plane,
        orElse: () => hitTestResults.first); // Fallback to first if no plane found specifically
    
    // Add Anchor
    var newAnchor = ARPlaneAnchor(
        transformation: singleHitTestResult.worldTransform);
    
    bool? didAddAnchor = await arAnchorManager!.addAnchor(newAnchor);
    if (didAddAnchor == true) {
      anchors.add(newAnchor);
      
      // Add Node (Football 3D Model)
      var newNode = ARNode(
          type: NodeType.localGLTF2,
          uri: "assets/models/football.glb",
          scale: vector.Vector3(0.2, 0.2, 0.2),
          position: vector.Vector3(0.0, 0.0, 0.0),
          rotation: vector.Vector4(1.0, 0.0, 0.0, 0.0));
      
      bool? didAddNodeToAnchor =
          await arObjectManager!.addNode(newNode, planeAnchor: newAnchor);
      
      if (didAddNodeToAnchor == true) {
        nodes.add(newNode);
        setState(() {
          _isObjectPlaced = true;
          if (_currentStep == 0 || _currentStep == 1) {
            _currentStep = 2; // Jump to "Step back"
          }
        });
      }
    }
  }

  void _nextInstruction() {
    setState(() {
      if (_currentStep < _instructions.length - 1) {
        _currentStep++;
      }
    });
  }

  void _resetAR() {
    _removeAllNodes();
    setState(() {
      _currentStep = 0;
      _isObjectPlaced = false;
    });
  }

  Future<void> _removeAllNodes() async {
    for (var node in nodes) {
      arObjectManager!.removeNode(node);
    }
    nodes.clear();
    for (var anchor in anchors) {
      arAnchorManager!.removeAnchor(anchor);
    }
    anchors.clear();
    setState(() {
      _isObjectPlaced = false;
    });
  }

  Future<void> _finishDrill() async {
    // Award XP
    await _profileService.addXP(50);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Drill Complete! +50 XP Awarded."))
      );
      Navigator.pop(context); // Return to previous screen
    }
  }
}
