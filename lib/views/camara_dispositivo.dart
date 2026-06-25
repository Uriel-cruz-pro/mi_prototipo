import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
class CamaraDispositivo extends StatefulWidget {


  final String id;
  const CamaraDispositivo({
    super.key,
    required this.id,
  });
  @override
  State<CamaraDispositivo> createState() =>
      _CamaraDispositivoState();
}
class _CamaraDispositivoState
extends State<CamaraDispositivo>{
  final RTCVideoRenderer videoRenderer =
      RTCVideoRenderer();
  MediaStream? camara;
  bool cargando = true;
  @override
  void initState(){
    super.initState();
    iniciarCamara();
  }
  Future<void> iniciarCamara() async {
    await videoRenderer.initialize();
    final permisos = {
      'audio': false,
      'video': {
        'facingMode':
        'environment',
        'width':720,
        'height':1280,
      }
    };
    camara =
    await navigator.mediaDevices
        .getUserMedia(
      permisos,
    );
    videoRenderer.srcObject = camara;
    setState((){
      cargando=false;
    });
  }
  @override
  Widget build(BuildContext context){
    if(cargando){
      return const Scaffold(
        backgroundColor:
        Colors.black,
        body:
        Center(
          child:
          CircularProgressIndicator(),
        ),
      );
    }
    return Scaffold(
      backgroundColor:
      Colors.black,
      body:
      SafeArea(
        child:
        RTCVideoView(
          videoRenderer,
          objectFit:

          RTCVideoViewObjectFit

              .RTCVideoViewObjectFitCover,
          mirror:

          false,
        ),

      ),

    );
  }
  @override
  void dispose(){
    videoRenderer.dispose();
    camara?.dispose();
    super.dispose();
  }
}