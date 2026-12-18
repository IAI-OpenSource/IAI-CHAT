package org.iai.ble_radio

import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothGattServer
import android.bluetooth.BluetoothGattServerCallback
import android.bluetooth.BluetoothGattService
import android.bluetooth.BluetoothManager
import android.bluetooth.le.AdvertiseCallback
import android.bluetooth.le.AdvertiseData
import android.bluetooth.le.AdvertiseSettings
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanFilter
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelUuid
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.UUID


class BleRadioPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        // UUID du service
        // sur 128 bits now 
        val SERVICE_UUID: UUID = UUID.fromString("6f1a7c2e-9b4d-4e8a-9c3f-1a2b3c4d5e6f")
        val WRITE_CHAR_UUID: UUID = UUID.fromString("6f1a7c2e-9b4d-4e8a-9c3f-1a2b3c4d5e70")
        val NOTIFY_CHAR_UUID: UUID = UUID.fromString("6f1a7c2e-9b4d-4e8a-9c3f-1a2b3c4d5e71")
        val CCCD_UUID: UUID = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb")
    }

    private var context: Context? = null
    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var eventSink: EventChannel.EventSink? = null

    // handler pour repasser sur le main threadavant de toucher au sink
    private val mainHandler = Handler(Looper.getMainLooper())

    private var bluetoothAdapter: BluetoothAdapter? = null
    private var gattServer: BluetoothGattServer? = null

   
 private var gattClient: BluetoothGatt? = null
    private var advertiser: android.bluetooth.le.BluetoothLeAdvertiser? = null
    private var scanner: android.bluetooth.le.BluetoothLeScanner? = null

    private var advertiseCallback: AdvertiseCallback? = null
    
private var scanCallback: ScanCallback? = null

    private var isServer = false
    private var isClient = false

    
    private val connectedDevices = mutableSetOf<BluetoothDevice>()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext

        methodChannel = MethodChannel(binding.binaryMessenger, "org.iai.ble_radio/methods")
        methodChannel?.setMethodCallHandler(this)

        eventChannel = EventChannel(binding.binaryMessenger, "org.iai.ble_radio/events")
        eventChannel?.setStreamHandler(this)

        val manager = context!!.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        bluetoothAdapter = manager.adapter
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
       
        methodChannel?.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)
        stopServer()
        stopClient()
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startServer" -> {
                if (!hasPermissions()) {
                    result.error("PERMISSION", "permissions bluetooth pas données", null)
                    return
                }
                startServer()
                result.success(null)
            }
            "startClient" -> {
                if (!hasPermissions()) {
                    result.error("PERMISSION", "permissions bluetooth pas données", null) // ou peut etre "Vous devez donner les permissions pour le bluetooth?"
                    return
                }
                startClient()
                result.success(null)
            }
            "stop" -> {
                stopServer()
                stopClient()
                result.success(null)
            }
            "send" -> {
                val bytes = call.argument<ByteArray>("bytes")
                if (bytes == null) {
                    result.error("ARGS", "faut passer bytes", null)
                    return
                }
                sendBytes(bytes)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    // envoie les bytes recu vers dart
    private fun emit(bytes: ByteArray) {
       
        mainHandler.post { eventSink?.success(bytes) }
    }

    private fun hasPermissions(): Boolean {
        val ctx = context ?: return false
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            ctx.checkSelfPermission(android.Manifest.permission.BLUETOOTH_SCAN) == PackageManager.PERMISSION_GRANTED &&
                ctx.checkSelfPermission(android.Manifest.permission.BLUETOOTH_ADVERTISE) == PackageManager.PERMISSION_GRANTED &&
                ctx.checkSelfPermission(android.Manifest.permission.BLUETOOTH_CONNECT) == PackageManager.PERMISSION_GRANTED
        } else {
            ctx.checkSelfPermission(android.Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        }
    }

    @SuppressLint("MissingPermission")
    private fun startServer() {
        if (isServer) return
        val ctx = context ?: return
        val manager = ctx.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        val adapter = manager.adapter ?: return

        //callback servrveur 
     
   gattServer = manager.openGattServer(ctx, object : BluetoothGattServerCallback() {
            override fun onConnectionStateChange(device: BluetoothDevice, status: Int, newState: Int) {
                if (newState == BluetoothGatt.STATE_CONNECTED) {
                    connectedDevices.add(device)
                    println("BLE_SERVER client connecte ${device.address}")
                } else if (newState == BluetoothGatt.STATE_DISCONNECTED) {
                    connectedDevices.remove(device)
                    println("BLE_SERVER client deconnecte ${device.address} status=$status")
                }
            }

            // on attend que le service soit vraiment ajoute avant d'annoncer
            override fun onServiceAdded(status: Int, service: BluetoothGattService) {
                if (status == BluetoothGatt.GATT_SUCCESS && service.uuid == SERVICE_UUID) {
                    println("BLE_SERVER service ajoute, on lance advertise")
                    startAdvertising()
                } else {
                    println("BLE_SERVER addService FAILED status=$status")
                }
            }

            override fun onCharacteristicWriteRequest(
                device: BluetoothDevice,
                requestId: Int,
                characteristic: BluetoothGattCharacteristic,
                preparedWrite: Boolean,
                responseNeeded: Boolean,
                offset: Int,
                value: ByteArray
            ) {
               
                if (characteristic.uuid == WRITE_CHAR_UUID) {
                    emit(value)
                    // si c'est ping, on repond pong 
                    if (String(value) == "ping") {
                        println("BLE_SERVER recu ping de ${device.address}, on repond pong")
                        sendNotify(device, "pong".toByteArray())
                    }
                }
                if (responseNeeded) {
                    gattServer?.sendResponse(device, requestId, BluetoothGatt.GATT_SUCCESS, 0, null)
                }
            }

            override fun onDescriptorWriteRequest(
                device: BluetoothDevice,
                requestId: Int,
                descriptor: BluetoothGattDescriptor,
                preparedWrite: Boolean,
                responseNeeded: Boolean,
                offset: Int,
                value: ByteArray
            ) {
               
                if (responseNeeded) {
                    gattServer?.sendResponse(device, requestId, BluetoothGatt.GATT_SUCCESS, 0, null)
                }
            }
        })

 
        val service = BluetoothGattService(SERVICE_UUID, BluetoothGattService.SERVICE_TYPE_PRIMARY)

        val writeChar = BluetoothGattCharacteristic(
            WRITE_CHAR_UUID,
            BluetoothGattCharacteristic.PROPERTY_WRITE or BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE,
            BluetoothGattCharacteristic.PERMISSION_WRITE
        )
        service.addCharacteristic(writeChar)

        val notifyChar = BluetoothGattCharacteristic(
            NOTIFY_CHAR_UUID,
 
           BluetoothGattCharacteristic.PROPERTY_NOTIFY,
            BluetoothGattCharacteristic.PERMISSION_READ
        )
        
        val cccd = BluetoothGattDescriptor(
            CCCD_UUID,
            BluetoothGattDescriptor.PERMISSION_READ or BluetoothGattDescriptor.PERMISSION_WRITE
        )
        notifyChar.addDescriptor(cccd)
        service.addCharacteristic(notifyChar)

        gattServer?.addService(service)

        // l'advertise se lance maintenant dans onServiceAdded (comme ca on annonce
        // seulement quand le service est vraiment pret)
        isServer = true
    }

    // advertise separe, appele depuis onServiceAdded
    @SuppressLint("MissingPermission")
    private fun startAdvertising() {
        val ctx = context ?: return
        val manager = ctx.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        val adapter = manager.adapter ?: return

        // lancer ladvertise pour que le client nous trouve
        advertiser = adapter.bluetoothLeAdvertiser
        val settings = AdvertiseSettings.Builder()
            .setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_LOW_LATENCY)
            .setConnectable(true)
            .setTimeout(0)
            .build()
        val data = AdvertiseData.Builder()
            .setIncludeDeviceName(false)
            .addServiceUuid(ParcelUuid(SERVICE_UUID))
            .build()

        val cb = object : AdvertiseCallback() {
            override fun onStartSuccess(settingsInEffect: AdvertiseSettings) {
                println("BLE_SERVER advertise OK")
            }
            override fun onStartFailure(errorCode: Int) {
                println("BLE_SERVER advertise FAILED code=$errorCode")
                // retry dans 2s, sinon on annonce jamais
                mainHandler.postDelayed({ if (isServer) startAdvertising() }, 2000)
            }
        }
        advertiseCallback = cb
        advertiser?.startAdvertising(settings, data, cb)
    }

    @SuppressLint("MissingPermission")
    private fun stopServer() {
        if (!isServer) return
        advertiseCallback?.let { advertiser?.stopAdvertising(it) }
        advertiseCallback = null
        gattServer?.close()
        gattServer = null
        connectedDevices.clear()
        isServer = false
    }

    @SuppressLint("MissingPermission")
    private fun startClient() {
        if (isClient) return
        val ctx = context ?: return
        val manager = ctx.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        val adapter = manager.adapter ?: return
        scanner = adapter.bluetoothLeScanner

        // filtre sur notre UUID, comme sa on trouve que les tel iai
        val filters = listOf(ScanFilter.Builder().setServiceUuid(ParcelUuid(SERVICE_UUID)).build())
        val settings = ScanSettings.Builder()
            .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
            .build()

        val cb = object : ScanCallback() {
            override fun onScanResult(callbackType: Int, result: ScanResult) {
              
                println("BLE_CLIENT scan trouve un device: ${result.device.address}")
                scanner?.stopScan(this)
                connectToDevice(result.device)
            }
            override fun onScanFailed(errorCode: Int) {
                println("BLE_CLIENT scan FAILED code=$errorCode")
                // retry dans 2s
                mainHandler.postDelayed({ if (isClient) startClient() }, 2000)
            }
        }
        scanCallback = cb
        scanner?.startScan(filters, settings, cb)
        isClient = true

           }


    @SuppressLint("MissingPermission")
    private fun connectToDevice(device: BluetoothDevice) {
        val gatt = device.connectGatt(context, false, object : BluetoothGattCallback() {
            override fun onConnectionStateChange(gatt: BluetoothGatt, status: Int, newState: Int) {
                if (newState == BluetoothGatt.STATE_CONNECTED) {
                    println("BLE_CLIENT connected a ${gatt.device.address}")
                    gatt.discoverServices()
                } else if (newState == BluetoothGatt.STATE_DISCONNECTED) {
                    println("BLE_CLIENT disconnected status=$status")
                    // retry on close et on relance le scan
                    gattClient?.close()
                    gattClient = null
                    if (isClient) {
                        mainHandler.postDelayed({ startClient() }, 2000)
                    }
                }
            }

            override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
                if (status != BluetoothGatt.GATT_SUCCESS) {
                    println("BLE_CLIENT discoverServices FAILED status=$status")
                    return
                }
                val service = gatt.getService(SERVICE_UUID) ?: return
                val notifyChar = service.getCharacteristic(NOTIFY_CHAR_UUID) ?: return
                gatt.setCharacteristicNotification(notifyChar, true)
                 
                  val cccd = notifyChar.getDescriptor(CCCD_UUID) ?: return
                cccd.value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
                gatt.writeDescriptor(cccd)
            }

         
            override fun onCharacteristicChanged(
                gatt: BluetoothGatt,
                characteristic: BluetoothGattCharacteristic,
                value: ByteArray
            ) {
                if (characteristic.uuid == NOTIFY_CHAR_UUID) emit(value)
            }

            @Deprecated("Deprecated in API 33")

              override fun onCharacteristicChanged(
                gatt: BluetoothGatt,
                characteristic: BluetoothGattCharacteristic
            ) {
                if (characteristic.uuid == NOTIFY_CHAR_UUID) {
                    characteristic.value?.let { emit(it) }
                }
            }
        })

        if (gatt == null) {
            println("BLE_CLIENT connectGatt FAILED")
            mainHandler.postDelayed({ if (isClient) startClient() }, 2000)
        } else {
            gattClient = gatt
        }
    }

    @SuppressLint("MissingPermission")
    private fun stopClient() {
        if (!isClient) return
        scanCallback?.let { scanner?.stopScan(it) }
        scanCallback = null
        gattClient?.disconnect()
        gattClient?.close()
        gattClient = null
        isClient = false
    }

    // envoie une notif a un device precis ,utilise pour le pong et pour sendBytes cote serveur
    @SuppressLint("MissingPermission")
    private fun sendNotify(device: BluetoothDevice, bytes: ByteArray) {
        val server = gattServer ?: return
        val service = server.getService(SERVICE_UUID) ?: return
        val notifyChar = service.getCharacteristic(NOTIFY_CHAR_UUID) ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            server.notifyCharacteristicChanged(device, notifyChar, false, bytes)
        } else {
            notifyChar.value = bytes
            server.notifyCharacteristicChanged(device, notifyChar, false)
        }
    }

    @SuppressLint("MissingPermission")
    private fun sendBytes(bytes: ByteArray) {
        if (isClient) {
            //r
            val gatt = gattClient ?: return
            val service = gatt.getService(SERVICE_UUID) ?: return
            val writeChar = service.getCharacteristic(WRITE_CHAR_UUID) ?: return
            writeChar.value = bytes
            writeChar.writeType = BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT
            gatt.writeCharacteristic(writeChar)
        } else if (isServer) {
            // la on spam tout le monde, plus tard faudra viser un device
            for (device in connectedDevices) {
                sendNotify(device, bytes)
            }
        }
    }
}