import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'Donut.dart';
import 'monthAndYear.dart';
import 'locationbased.dart';


class Updated extends StatefulWidget {
  const Updated({super.key});

  @override
  State<Updated> createState() => _UpdatedState();
}

class _UpdatedState extends State<Updated> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Color.fromARGB(255, 255, 255, 255),
      body: Container(
        width: screenWidth ,
        height: screenHeight,
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  height: screenHeight * 0.45,
                  width: screenWidth * 0.45,
                  // decoration: BoxDecoration(
                  //    color: Colors.green,
                  //     borderRadius: BorderRadius.all(Radius.circular(30.0))),
        
                  child: Card(
                    elevation: 4,
                    child: ChartPage(),
                  ),
                ),
                Container(
                  height: screenHeight * 0.45,
                  width: screenWidth * 0.55,
                  child: Card(
                    elevation: 4,
                    child: Donutgraph(),
                  ),
                ),
              ],
            ),
            Container(
             height: screenHeight * 0.45,
              width: screenWidth ,
              // decoration: BoxDecoration(
              //    color: Colors.green,
              //     borderRadius: BorderRadius.all(Radius.circular(30.0))),
            
              child: Card(
                elevation: 4,
                child: LocationBased(),
              ),
            ),
        
          ],
        ),
      ),
    );
  }
}


