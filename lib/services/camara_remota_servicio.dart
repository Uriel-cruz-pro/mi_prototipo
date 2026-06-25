import 'package:supabase_flutter/supabase_flutter.dart';


class CamaraRemotaServicio{


final cliente =
Supabase.instance.client;



Future<void> actualizarConexion({

required String id,

required String ip,

}) async{


await cliente

.from('dispositivos')

.update({


'ip_local':

ip,


'estado':

'conectado',


'ultima_conexion':

DateTime.now()

.toIso8601String(),



})


.eq(

'id',

id,

);



}



}