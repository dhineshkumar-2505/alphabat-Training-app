import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// Singleton BLE Service for communicating with ESP32 AlphabetBoard
class BleService {
  static final BleService _instance = BleService._internal();
  factory BleService() => _instance;
  BleService._internal();

  // ESP32 device name
  static const String deviceName = 'AlphabetBoard';
  
  // Connection state
  BluetoothDevice? _device;
  BluetoothCharacteristic? _writeCharacteristic;
  bool _isConnecting = false;
  
  bool get isConnected => _device != null && _writeCharacteristic != null;

  /// Check and request Bluetooth permissions (Android runtime)
  Future<bool> checkPermissions() async {
    // Check if Bluetooth is supported
    if (!await FlutterBluePlus.isSupported) {
      debugPrint('BLE: Bluetooth not supported on this device');
      return false;
    }
    
    // Check if Bluetooth is ON
    final adapterState = await FlutterBluePlus.adapterState.first;
    if (adapterState != BluetoothAdapterState.on) {
      debugPrint('BLE: Bluetooth is OFF, requesting to turn on');
      await FlutterBluePlus.turnOn();
      // Wait a moment for Bluetooth to turn on
      await Future.delayed(const Duration(seconds: 1));
    }
    
    return true;
  }

  /// Scan for AlphabetBoard and connect (5 second timeout)
  Future<bool> scanAndConnect() async {
    if (_isConnecting) return false;
    if (isConnected) return true;
    
    _isConnecting = true;
    debugPrint('BLE: Starting scan for $deviceName...');
    
    try {
      // Check permissions and Bluetooth state
      if (!await checkPermissions()) {
        _isConnecting = false;
        return false;
      }
      
      // Start scanning with 5 second timeout
      BluetoothDevice? foundDevice;
      
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
      
      // Listen for scan results
      await for (final results in FlutterBluePlus.scanResults) {
        for (final result in results) {
          if (result.device.platformName == deviceName) {
            foundDevice = result.device;
            await FlutterBluePlus.stopScan();
            break;
          }
        }
        if (foundDevice != null) break;
      }
      
      if (foundDevice == null) {
        debugPrint('BLE: AlphabetBoard not found');
        _isConnecting = false;
        return false;
      }
      
      debugPrint('BLE: Found $deviceName, connecting...');
      _device = foundDevice;
      
      // Connect to device
      await _device!.connect(timeout: const Duration(seconds: 5));
      debugPrint('BLE: Connected!');
      
      // Discover services (CRITICAL)
      debugPrint('BLE: Discovering services...');
      final services = await _device!.discoverServices();
      
      // Find writable characteristic
      for (final service in services) {
        for (final characteristic in service.characteristics) {
          if (characteristic.properties.write || characteristic.properties.writeWithoutResponse) {
            _writeCharacteristic = characteristic;
            debugPrint('BLE: Found writable characteristic: ${characteristic.uuid}');
            break;
          }
        }
        if (_writeCharacteristic != null) break;
      }
      
      if (_writeCharacteristic == null) {
        debugPrint('BLE: No writable characteristic found');
        await _device!.disconnect();
        _device = null;
        _isConnecting = false;
        return false;
      }
      
      // Listen for unexpected disconnection
      _device!.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          debugPrint('BLE: Device disconnected unexpectedly');
          _device = null;
          _writeCharacteristic = null;
        }
      });
      
      _isConnecting = false;
      return true;
      
    } catch (e) {
      debugPrint('BLE Error: $e');
      _device = null;
      _writeCharacteristic = null;
      _isConnecting = false;
      return false;
    }
  }

  /// Send command to ESP32 (UTF-8 text, withoutResponse)
  Future<bool> sendCommand(String command) async {
    if (_writeCharacteristic == null) {
      debugPrint('BLE: Cannot send - not connected');
      return false;
    }
    
    try {
      final bytes = utf8.encode(command);
      await _writeCharacteristic!.write(bytes, withoutResponse: true);
      debugPrint('BLE: Sent command: $command');
      return true;
    } catch (e) {
      debugPrint('BLE Error sending command: $e');
      return false;
    }
  }

  /// Disconnect (only call when app closes)
  Future<void> disconnect() async {
    if (_device != null) {
      await _device!.disconnect();
      _device = null;
      _writeCharacteristic = null;
      debugPrint('BLE: Disconnected');
    }
  }
}
