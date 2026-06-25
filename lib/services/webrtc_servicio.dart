import 'package:supabase_flutter/supabase_flutter.dart';


class WebRTCServicio{


final cliente =
Supabase.instance.client;



Future<void> guardarOferta({

required String dispositivoId,

required String oferta,

}) async{


await cliente

.from('dispositivos')

.update({

'senal':

oferta,


'estado':

'conectado',



'ultima_conexion':

DateTime.now()

.toIso8601String(),


})

.eq(

'id',

dispositivoId,

);



}






Future<String?> obtenerOferta(

String dispositivoId

) async{


final data = await cliente

.from('dispositivos')

.select('senal')

.eq(

'id',

dispositivoId,

)

.single();



return data['senal'];



}


}