import 'package:flutter/material.dart';



class Imagesplash extends StatelessWidget {
  const Imagesplash({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height*0.6,
      width: MediaQuery.sizeOf(context).width,
      child: Image.asset("assets/images/splash.png",fit: BoxFit.cover,),
    );
  }
}
