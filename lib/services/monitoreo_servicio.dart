import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';


class MonitoreoServicio {


final SupabaseClient cliente =
Supabase.instance.client;



// GUARDAR FOTO

Future<bool> guardarFoto(

File imagen,

String idPlanta,

) async {


try {



final fecha =
DateTime.now();



String mes =
nombreMes(fecha.month);





String nombreFoto =


"foto_"

"${fecha.year}-"

"${fecha.month.toString().padLeft(2,'0')}-"

"${fecha.day.toString().padLeft(2,'0')}_"

"${fecha.hour.toString().padLeft(2,'0')}-"

"${fecha.minute.toString().padLeft(2,'0')}-"

"${fecha.second.toString().padLeft(2,'0')}"

".jpg";






String ruta =


"${fecha.year}/"

"$mes/"

"${fecha.day}/"

"$nombreFoto";






await cliente.storage

.from('monitoreo')

.upload(

ruta,

imagen,

fileOptions:

const FileOptions(

contentType:

'image/jpeg',

),

);







final url =

cliente.storage

.from('monitoreo')

.getPublicUrl(

ruta,

);







await cliente

.from('fotos')

.insert({

'fecha':

fecha.toIso8601String(),


'id_planta':

idPlanta,


'ruta_foto':

url,

});






print(

"FOTO GUARDADA"

);



return true;



}catch(e){



print(

"ERROR GUARDANDO FOTO"

);



print(e);



return false;


}



}







// ELIMINAR FOTOS ANTIGUAS

Future<void> eliminarFotosAntiguas() async {


try{



final limite =

DateTime.now()

.subtract(

const Duration(days:7),

);






final fotos = await cliente

.from('fotos')

.select()

.lt(

'fecha',

limite.toIso8601String(),

);







for(var foto in fotos){





final url =

foto['ruta_foto'];





final partes =

url.split('/monitoreo/');






if(partes.length > 1){



await cliente.storage

.from('monitoreo')

.remove([

partes[1]

]);



}






await cliente

.from('fotos')

.delete()

.eq(

'id',

foto['id'],

);



}






print(

"FOTOS ANTIGUAS ELIMINADAS"

);





}catch(e){



print(

"ERROR LIMPIANDO FOTOS"

);



print(e);



}



}









String nombreMes(int mes){


switch(mes){


case 1:

return "Enero";


case 2:

return "Febrero";


case 3:

return "Marzo";


case 4:

return "Abril";


case 5:

return "Mayo";


case 6:

return "Junio";


case 7:

return "Julio";


case 8:

return "Agosto";


case 9:

return "Septiembre";


case 10:

return "Octubre";


case 11:

return "Noviembre";


default:

return "Diciembre";


}



}


}