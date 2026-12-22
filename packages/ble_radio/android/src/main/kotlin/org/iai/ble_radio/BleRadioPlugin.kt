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
import java.util.concurrent.CopyOnWriteArraySet


class BleRadioPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        // UUID du service
        // 128 bits, propre a IAI-CHAT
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

    // runnables de retry, pour pouvoir les annuler quand on stop
    private var clientRetryRunnable: Runnable? = null
    private var advertiseRetryRunnable: Runnable? = null

    private var isServer = false
    private var isClient = false


    // modifie depuis les threads bluetooth, parcouru depuis le main thread
    private val connectedDevices = CopyOnWriteArraySet<BluetoothDevice>()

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
                val adapter = bluetoothAdapter
                if (adapter == null) {
                    println("BLE_SERVER pas de bluetooth sur cet appareil")
                    result.error("NO_BT", "pas de bluetooth sur cet appareil", null)
                    return
                }
                if (!adapter.isEnabled) {
                    println("BLE_SERVER bluetooth eteint")
                    result.error("BT_OFF", "bluetooth eteint", null)
                    return
                }
                if (startServer()) {
                    result.success(null)
                } else {
                    result.error("SERVER", "impossible de demarrer le serveur bluetooth", null)
                }
            }
            "startClient" -> {
                if (!hasPermissions()) {
                    result.error("PERMISSION", "permissions bluetooth pas données", null) // ou peut etre "Vous devez donner les permissions pour le bluetooth?"
                    return
                }
                val adapter = bluetoothAdapter
                if (adapter == null) {
                    println("BLE_CLIENT pas de bluetooth sur cet appareil")
                    result.error("NO_BT", "pas de bluetooth sur cet appareil", null)
                    return
                }
                if (!adapter.isEnabled) {
                    println("BLE_CLIENT bluetooth eteint")
                    result.error("BT_OFF", "bluetooth eteint", null)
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

    // planifie un retry d'advertise, annulable via advertiseRetryRunnable
    private fun scheduleAdvertiseRetry() {
        advertiseRetryRunnable?.let { mainHandler.removeCallbacks(it) }
        val r = Runnable {
            advertiseRetryRunnable = null
            if (isServer) startAdvertising()
        }
        advertiseRetryRunnable = r
        mainHandler.postDelayed(r, 2000)
    }

    @SuppressLint("MissingPermission")
    private fun startServer(): Boolean {
        if (isServer) return true
        val ctx = context ?: return false
        val manager = ctx.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        val adapter = manager.adapter ?: return false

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
                    mainHandler.post { if (isServer) startAdvertising() }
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
                    // si c'est "ping", on repond "pong" au client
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
                // le serveur doit enregistrer la valeur du descripteur avant de repondre
                // sinon le pong peut ne pas partir
                descriptor.value = value
                if (responseNeeded) {
                    gattServer?.sendResponse(device, requestId, BluetoothGatt.GATT_SUCCESS, 0, null)
                }
            }
        })

        if (gattServer == null) {
            println("BLE_SERVER openGattServer FAILED")
            return false
        }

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

        // avant addService, pour que onServiceAdded voie  le serveur actif
        isServer = true
        if (gattServer?.addService(service) != true) {
            println("BLE_SERVER addService FAILED")
            stopServer()
            return false
        }

        // l'advertise se lance maintenant dans onServiceAdded (comme ca on annonce
        // seulement quand le service est ready)
        return true
    }

    // advertise separe, appele depuis onServiceAdded
    @SuppressLint("MissingPermission")
    private fun startAdvertising() {
        val ctx = context ?: return
        val manager = ctx.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        val adapter = manager.adapter ?: return

        // lancer l'advertise pour que le client nous trouve
        val adv = adapter.bluetoothLeAdvertiser
        if (adv == null) {
            println("BLE_SERVER advertise pas supporte sur cet appareil")
            return
        }
        advertiser = adv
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
                scheduleAdvertiseRetry()
            }
        }
        advertiseCallback = cb
        advertiser?.startAdvertising(settings, data, cb)
    }

    @SuppressLint("MissingPermission")
    private fun stopServer() {
        if (!isServer) return
        advertiseRetryRunnable?.let { mainHandler.removeCallbacks(it) }
        advertiseRetryRunnable = null
        advertiseCallback?.let { advertiser?.stopAdvertising(it) }
        advertiseCallback = null
        gattServer?.close()
        gattServer = null
        connectedDevices.clear()
        isServer = false
    }

    // planifie un retry de scan/connexion, annulable via clientRetryRunnable
    private fun scheduleClientRetry() {
        clientRetryRunnable?.let { mainHandler.removeCallbacks(it) }
        val r = Runnable {
            clientRetryRunnable = null
            // on ne relance que si le client est toujours voulu
            if (isClient) {
                isClient = false
                startClient()
            }
        }
        clientRetryRunnable = r
        mainHandler.postDelayed(r, 2000)
    }

    @SuppressLint("MissingPermission")
    private fun startClient() {
        if (isClient) return
        val ctx = context ?: return
        val manager = ctx.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        val adapter = manager.adapter ?: return
        if (!adapter.isEnabled) {
            println("BLE_CLIENT bluetooth eteint, retry dans 2s")
            isClient = true
            scheduleClientRetry()
            return
        }
        val sc = adapter.bluetoothLeScanner
        if (sc == null) {
            println("BLE_CLIENT scan pas supporte sur cet appareil")
            isClient = true
            scheduleClientRetry()
            return
        }
        scanner = sc

        // filtre sur notre UUID, comme sa on trouve que les tel iai
        val filters = listOf(ScanFilter.Builder().setServiceUuid(ParcelUuid(SERVICE_UUID)).build())
        val settings = ScanSettings.Builder()
            .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
            .build()

        val cb = object : ScanCallback() {
            override fun onScanResult(callbackType: Int, result: ScanResult) {

                println("BLE_CLIENT scan trouve un device: ${result.device.address}")
                scanner?.stopScan(this)
                // plusieurs resultats peuvent arriver avant l'arret du scan : une seule connexion
                if (!isClient || gattClient != null) return
                connectToDevice(result.device)
            }
            override fun onScanFailed(errorCode: Int) {
                println("BLE_CLIENT scan FAILED code=$errorCode")
                // retry dans 2s
                scheduleClientRetry()
            }
        }
        scanCallback = cb
        scanner?.startScan(filters, settings, cb)
        isClient = true

    }

    // ferme la connexion ratee et relance le scan, toujours sur le main thread
    @SuppressLint("MissingPermission")
    private fun restartClient(gatt: BluetoothGatt) {
        mainHandler.post {
            val estCourant = gattClient === gatt
            gatt.disconnect()
            gatt.close()
            if (estCourant) {
                gattClient = null
                scheduleClientRetry()
            }
        }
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
                    // retry
                    restartClient(gatt)
                }
            }

            override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
                if (status != BluetoothGatt.GATT_SUCCESS) {
                    println("BLE_CLIENT discoverServices FAILED status=$status")
                    // on ferme et on retente, sinon on reste bloqué sans service
                    restartClient(gatt)
                    return
                }
                val notifyChar = gatt.getService(SERVICE_UUID)?.getCharacteristic(NOTIFY_CHAR_UUID)
                val cccd = notifyChar?.getDescriptor(CCCD_UUID)
                if (notifyChar == null || cccd == null) {
                    println("BLE_CLIENT service ou caracteristique introuvable")
                    restartClient(gatt)
                    return
                }
                gatt.setCharacteristicNotification(notifyChar, true)

                cccd.value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
                if (!gatt.writeDescriptor(cccd)) {
                    println("BLE_CLIENT abonnement aux notifications FAILED")
                    restartClient(gatt)
                }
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
        }, BluetoothDevice.TRANSPORT_LE)

        if (gatt == null) {
            println("BLE_CLIENT connectGatt FAILED")
            scheduleClientRetry()
        } else {
            gattClient = gatt
        }
    }

    @SuppressLint("MissingPermission")
    private fun stopClient() {
        if (!isClient) return
        clientRetryRunnable?.let { mainHandler.removeCallbacks(it) }
        clientRetryRunnable = null
        // stopScan leve une exception si le bluetooth est deja eteint
        if (bluetoothAdapter?.isEnabled == true) {
            scanCallback?.let { scanner?.stopScan(it) }
        }
        scanCallback = null
        gattClient?.disconnect()
        gattClient?.close()
        gattClient = null
        isClient = false
    }

    // envoie une notif a un device precis (utilise pour le pong et pour sendBytes cote serveur)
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
            val gatt = gattClient
            val writeChar = gatt?.getService(SERVICE_UUID)?.getCharacteristic(WRITE_CHAR_UUID)
            if (gatt == null || writeChar == null) {
                println("BLE_CLIENT pas encore connecte, envoi ignore")
                return
            }
            writeChar.value = bytes
            writeChar.writeType = BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT
            if (!gatt.writeCharacteristic(writeChar)) {
                println("BLE_CLIENT write refuse, envoi ignore")
            }
        } else if (isServer) {
            // la on spam tout le monde, plus tard faudra viser un device
            for (device in connectedDevices) {
                sendNotify(device, bytes)
            }
        }
    }
}
