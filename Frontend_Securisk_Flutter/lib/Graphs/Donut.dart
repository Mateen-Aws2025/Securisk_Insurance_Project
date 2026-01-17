import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:loginapp/Colours.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../Service.dart';


class ChartData {
  final String x;
  final int y;
  Color color;

  ChartData(this.x, this.y, this.color);
}

Future<List<ChartData>> fetchData() async {
  var headers = await ApiServices.getHeaders();
  var response = await http.get(
    Uri.parse(ApiServices.baseUrl + ApiServices.dashboard_api),
    headers: headers,
  );
  // final response = await http.get(apiUrl);

  if (response.statusCode == 200) {
    final List<dynamic> data = json.decode(response.body);

    final List<Color> colors = [
      Colors.grey,
      Colors.green,
      Colors.red,
      SecureRiskColours.Button_Color
    ];

    return data
        .where((entry) => entry[0] != "Total") // Filter out "Total"
        .toList()
        .asMap()
        .entries
        .map((entry) {
      final index = entry.key;
      final color = colors[index % colors.length];
      return ChartData(
        entry.value[0] ?? "Unknown",
        entry.value[1] as int,
        color,
      );
    }).toList();
  } else {
    throw Exception('Failed to load data from the API');
  }
}

class Donutgraph extends StatelessWidget {
  late int _totalCount;
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: FutureBuilder<List<ChartData>>(
          future: fetchData(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasData) {
                final chartData = snapshot.data;
                num maxDataValue = chartData?.fold<num>(
                        0, (max, data) => data.y > max ? data.y : max) ??
                    0;
                _totalCount =
                    chartData?.fold<int>(0, (total, data) => total + data.y) ??
                        0;
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        color: SecureRiskColours.Table_Heading_Color,
                        child: Row(children: [
                          IconButton(
                              onPressed: () {},
                              icon: Icon(Icons.bar_chart_outlined),
                              color: SecureRiskColours.Button_Color),
                          Text(
                            "RFQ Percentage",
                            style: TextStyle(
                                color: SecureRiskColours.table_Text_Color),
                          )
                        ]),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SfCircularChart(
                                  series: <CircularSeries>[
                                    DoughnutSeries<ChartData, String>(
                                      dataSource: chartData,
                                      xValueMapper: (ChartData data, _) =>
                                          data.x,
                                      yValueMapper: (ChartData data, _) =>
                                          data.y,
                                      pointColorMapper: (ChartData data, _) =>
                                          data.color,
                                      explode: true,
                                      explodeIndex: 1,
                                    ),
                                  ],
                                ),
                                Positioned(
                                  child: Text(
                                    'Total: $_totalCount',
                                    style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        // color: SecureRiskColours.Button_Color
                                        color: Colors.black),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // SizedBox(width: 20),
                          // SizedBox(width: 20),
                          Padding(
                            padding: EdgeInsets.only(top: 8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: chartData!.map((data) {
                                double progress = (data.y / maxDataValue);
                                return Padding(
                                  padding: EdgeInsets.only(top: 38.0),
                                  child: Row(
                                    children: [
                                      SizedBox(width: 6),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            data.x,
                                            style: GoogleFonts.poppins(
                                                color: Colors.black,
                                                // SecureRiskColours.Button_Color,
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      SizedBox(width: 10),
                                      SizedBox(
                                        //  width: screenWidth * 0.090,
                                        height: screenWidth * 0.012,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              width: progress * 50,
                                              height: screenWidth * 0.10,
                                              color: data.color,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              "${data.y}",
                                              style: GoogleFonts.poppins(
                                                  color: Colors.black,
                                                  //  SecureRiskColours.Button_Color,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
                //   Padding(
                //     padding: EdgeInsets.only(top: 8.0),
                //     child: Column(
                //       children: chartData!.map((data) {
                //         double progress = (data.y / maxDataValue);
                //         return Padding(
                //           padding: EdgeInsets.only(top: 13.0),
                //           child: Column(
                //             children: [
                //               Text(data.x,
                //                   style: GoogleFonts.poppins(
                //                       fontSize: 15,
                //                       fontWeight: FontWeight.bold)),
                //               SizedBox(height: 08),
                //               SizedBox(
                //                 width: screenWidth * 0.09,
                //                 height: 12,
                //                 child: Row(
                //                   children: [
                //                     Container(
                //                       width: progress * 50,
                //                       height: 18,
                //                       color: data.color,
                //                     ),
                //                     SizedBox(width: 6),
                //                     Text(
                //                       "${data.y}",
                //                       style: GoogleFonts.poppins(
                //                           fontSize: 10,
                //                           fontWeight: FontWeight.bold),
                //                     ),
                //                   ],
                //                 ),
                //               ),
                //               // SizedBox(height: 05),
                //             ],
                //           ),
                //         );
                //       }).toList(),
                //     ),
                //   ),
                //     ],
                //   ),
                // );
              } else if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }
            }
            return CircularProgressIndicator();
          },
        ),
      ),
    );
  }
}


// class Donutgraph extends StatelessWidget {
//   late int _totalCount;

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;

//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: Scaffold(
//         body: FutureBuilder<List<ChartData>>(
//           future: fetchData(),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.done) {
//               if (snapshot.hasData) {
//                 final chartData = snapshot.data;
//                 num maxDataValue = chartData?.fold<num>(
//                         0, (max, data) => data.y > max ? data.y : max) ?? 0;
//                 _totalCount =chartData?.fold<int>(0, (total, data) => total + data.y) ?? 0;
//                 return SingleChildScrollView(
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Flexible(
//                         child: Padding(
//                           padding: EdgeInsets.only(top: 1.0),
//                           child: Container(
//                             child: Stack(
//                               alignment: Alignment.center,
//                               children: [
//                                 SfCircularChart(
//                                   series: <CircularSeries>[
//                                     DoughnutSeries<ChartData, String>(
//                                       dataSource: chartData,
//                                       xValueMapper: (ChartData data, _) => data.x,
//                                       yValueMapper: (ChartData data, _) => data.y,
//                                       pointColorMapper: (ChartData data, _) =>
//                                           data.color,
//                                       explode: true,
//                                       explodeIndex: 1,
//                                     ),
//                                   ],
//                                 ),
//                                 Positioned(
//                                   child: Text(
//                                     'Total: $_totalCount',
//                                     style: GoogleFonts.poppins(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                       SizedBox(width: 20),
//                       Flexible(
//                         child: Padding(
//                           padding: EdgeInsets.only(top: 8.0),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: chartData!.map((data) {
//                               double progress = (data.y / maxDataValue);
//                               return Padding(
//                                 padding: EdgeInsets.only(left: 13.0),
//                                 child: Row(
//                                   children: [
//                                     Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           data.x,
//                                           style: GoogleFonts.poppins(
//                                             fontSize: 15,
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     SizedBox(width: 10),
//                                     SizedBox(
//                                       width: screenWidth * 0.50,
//                                       height: 12,
//                                       child: Row(
//                                         children: [
//                                           Container(
//                                             width: progress * 50,
//                                             height: 12,
//                                             color: data.color,
//                                           ),
//                                           SizedBox(width: 6),
//                                           Text(
//                                             "${data.y}",
//                                             style: GoogleFonts.poppins(
//                                               fontSize: 11,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               );
//                             }).toList(),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               } else if (snapshot.hasError) {
//                 return Text('Error: ${snapshot.error}');
//               }
//             }
//             return CircularProgressIndicator();
//           },
//         ),
//       ),
//     );
//   }
// }