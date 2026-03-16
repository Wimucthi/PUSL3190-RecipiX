import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../models/ar_models.dart';

class ARService extends ChangeNotifier {
  bool _isARActive = false;
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  int _currentStepIndex = 0;
  ARRecipe? _currentRecipe;
  bool _isCameraInitialized = false;
  
  bool get isARActive => _isARActive;
  CameraController? get cameraController => _cameraController;
  bool get isCameraInitialized => _isCameraInitialized;
  int get currentStepIndex => _currentStepIndex;
  ARRecipe? get currentRecipe => _currentRecipe;
  
  RecipeStep? get currentStep {
    if (_currentRecipe == null || _currentStepIndex >= _currentRecipe!.steps.length) {
      return null;
    }
    return _currentRecipe!.steps[_currentStepIndex];
  }
  
  bool get hasNextStep {
    if (_currentRecipe == null) return false;
    return _currentStepIndex < _currentRecipe!.steps.length - 1;
  }
  
  bool get hasPreviousStep {
    return _currentStepIndex > 0;
  }
  
  Future<void> initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.high,
          enableAudio: false,
        );
        
        await _cameraController!.initialize();
        _isCameraInitialized = true;
        notifyListeners();
      }
    } catch (e) {
      print('Error initializing camera: $e');
      _isCameraInitialized = false;
    }
  }
  
  Future<void> startARMode(ARRecipe recipe) async {
    _currentRecipe = recipe;
    _currentStepIndex = 0;
    _isARActive = true;
    
    if (!_isCameraInitialized) {
      await initializeCamera();
    }
    
    notifyListeners();
  }
  
  void stopARMode() {
    _isARActive = false;
    _currentStepIndex = 0;
    _currentRecipe = null;
    notifyListeners();
  }
  
  void nextStep() {
    if (hasNextStep) {
      _currentStepIndex++;
      notifyListeners();
    }
  }
  
  void previousStep() {
    if (hasPreviousStep) {
      _currentStepIndex--;
      notifyListeners();
    }
  }
  
  void goToStep(int index) {
    if (_currentRecipe != null && index >= 0 && index < _currentRecipe!.steps.length) {
      _currentStepIndex = index;
      notifyListeners();
    }
  }
  
  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }
}
