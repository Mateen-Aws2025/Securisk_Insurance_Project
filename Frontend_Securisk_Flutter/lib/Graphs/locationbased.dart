import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:loginapp/Colours.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../FreshPolicyFields/CustonDropdown.dart';
import '../Service.dart';

class Location {
  final int locationId;
  final String locationName;

  Location({required this.locationId, required this.locationName});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      locationId: json['locationId'],
      locationName: json['locationName'],
    );
  }
}

class LocationBased extends StatefulWidget {
  @override
  _LocationBasedState createState() => _LocationBasedState();
}

class _LocationBasedState extends State<LocationBased> {
  List<Location> locations = [];
  int? selectedLocationId;

  @override
  void initState() {
    super.initState();
    fetchData();
    // Set the default value to Hyderabad
    selectedLocationId = 254;
    fetchData1();
  }

  Future<void> fetchData() async {
    try {
      var headers = await ApiServices.getHeaders();
      var response = await http.get(
        Uri.parse(ApiServices.baseUrl + ApiServices.get_all_locations),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          locations = data.map((item) => Location.fromJson(item)).toList();
        });
      } else {
        throw Exception(
            'Failed to load location data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching location data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            height: 40,
            color: SecureRiskColours.Table_Heading_Color,
            child: Row(
                //crossAxisAlignment: CrossAxisAlignment.end,
                //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                      onPressed: () {},
                      icon: Icon(Icons.bar_chart_outlined),
                      color: SecureRiskColours.Button_Color),
                  Text(
                    "RFQ COUNT Location-wise ",
                    style: TextStyle(color: SecureRiskColours.table_Text_Color),
                  ),
                  SizedBox(
                    width: 300,
                  ),
                  Text(
                    "Select the Location :",
                    style: TextStyle(color: SecureRiskColours.table_Text_Color),
                  ),
                  Container(
                    height: 25,
                    child: CustomDropdown<int>(
                      value: selectedLocationId,
                      onChanged: (int? newValue) {
                        setState(() {
                          selectedLocationId = newValue;
                          fetchData1();
                        });
                      },
                      items: locations.map((Location location) {
                        return DropdownMenuItem<int>(
                          value: location.locationId,
                          child: Text(
                            location.locationName,
                            style: TextStyle(
                              fontSize: 14.0,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: FutureBuilder<List<List<dynamic>>>(
                future: fetchData1(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else {
                    try {
                      // Use HorizontalColumnChart instead of VerticalColumnChart
                      return StackedBarChart(data: snapshot.data!);
                    } catch (e) {
                      return Text('Error rendering chart: $e');
                    }
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<List<List<dynamic>>> fetchData1() async {
    try {
      var headers = await ApiServices.getHeaders();
      var response = await http.get(
        Uri.parse(
          ApiServices.baseUrl +
              ApiServices.get_dashboard_count +
              '/$selectedLocationId',
        ),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> chartDataList = json.decode(response.body);

        final processedChartData = chartDataList.map((data) {
          return [
            data['appStatus'].toString(),
            int.parse(data['count'].toString()), // Convert to int
          ];
        }).toList();
        Set<String> allAppStatus =
            chartDataList.map((data) => data['appStatus'].toString()).toSet();
        allAppStatus.forEach((status) {
          if (!processedChartData.any((data) => data[0] == status)) {
            processedChartData.add([status, 0]);
          }
        });
        processedChartData
            .sort((a, b) => a[0].toString().compareTo(b[0].toString()));
        return processedChartData;
      } else {
        print('Failed to load data. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        throw Exception(
            'Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching data: $e');
      throw Exception('Error fetching data: $e');
    }
  }
}

class StackedBarChart extends StatelessWidget {
  final List<List<dynamic>> data;

  StackedBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      child: StackedBar(data: data),
    );
  }
}

class StackedBar extends StatefulWidget {
  final List<List<dynamic>> data;
  StackedBar({Key? key, required this.data}) : super(key: key);
  @override
  _StackedBar createState() => _StackedBar();
}

class _StackedBar extends State<StackedBar> {
  late List<ChartSampleData> _chartData;
  late TooltipBehavior _tooltipBehavior;

  final List<Color> barColors = [
    // const Color.fromARGB(255, 243, 198, 132)
    SecureRiskColours.Button_Color
  ];

  @override
  void initState() {
    _chartData = getChartData(widget.data);
    _tooltipBehavior = TooltipBehavior(enable: true);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double maxValue = _chartData
        .map((data) => data.count.toDouble())
        .reduce((a, b) => a > b ? a : b);
    double interval = calculateInterval(maxValue);
    return SafeArea(
      child: Scaffold(
        body: SfCartesianChart(
          legend: Legend(isVisible: true),
          tooltipBehavior: _tooltipBehavior,
          series: <StackedBarSeries>[
            StackedBarSeries<ChartSampleData, String>(
              dataSource: _chartData,
              name: '''RFQ Count Location Based''',
              xValueMapper: (ChartSampleData data, _) => data.x,
              yValueMapper: (ChartSampleData data, _) => data.count.toInt(),
              color: barColors[0],

              dataLabelSettings: DataLabelSettings(isVisible: true),
              width: 0.3, // Adjust the width as needed
            ),
          ],
          primaryXAxis: CategoryAxis(
            majorGridLines: MajorGridLines(width: 0),
            labelRotation: -45, // Rotate labels for better visibility
          ),
          primaryYAxis: NumericAxis(
            labelFormat: '{value}',
            axisLine: AxisLine(width: 0),
            interval: interval, // Hide Y-axis line for better appearance
          ),
        ),
      ),
    );
  }

  List<ChartSampleData> getChartData(List<List<dynamic>> apiData) {
    return apiData.map((data) {
      return ChartSampleData(
        data[0].toString(),
        data[1],
        color: barColors[0],
      );
    }).toList();
  }

  double calculateInterval(maxValue) {
    if (maxValue <= 5) {
      return 1; // Example: If maxValue is less than or equal to 5, set interval to 1
    } else if (maxValue <= 10) {
      return 2; // Example: If maxValue is less than or equal to 10, set interval to 2
    } else {
      return 5; // Default interval
    }
  }
}

double calculateInterval(double maxValue) {
  // Choose an appropriate interval based on the maxValue
  if (maxValue <= 5) {
    return 1; // Example: If maxValue is less than or equal to 5, set interval to 1
  } else if (maxValue <= 10) {
    return 2; // Example: If maxValue is less than or equal to 10, set interval to 2
  } else {
    return 5; // Default interval
  }
}

class ChartSampleData {
  ChartSampleData(this.x, this.count, {required this.color});
  final String x;
  final int count;
  final Color color;
}

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:syncfusion_flutter_charts/charts.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import '../FreshPolicyFields/CustonDropdown.dart';
// import '../Service.dart';

// class Location {
//   final int locationId;
//   final String locationName;

//   Location({required this.locationId, required this.locationName});

//   factory Location.fromJson(Map<String, dynamic> json) {
//     return Location(
//       locationId: json['locationId'],
//       locationName: json['locationName'],
//     );
//   }
// }

// class LocationBased extends StatefulWidget {
//   @override
//   _LocationBasedState createState() => _LocationBasedState();
// }

// class _LocationBasedState extends State<LocationBased> {
//   List<Location> locations = [];
//   int? selectedLocationId;
//   late GoogleMapController _mapController;

//   @override
//   void initState() {
//     super.initState();
//     fetchData();
//     // Set the default value to Hyderabad
//     selectedLocationId = 254;
//     fetchData1();
//   }

//   Future<void> fetchData() async {
//     try {
//       var headers = await ApiServices.getHeaders();
//       var response = await http.get(
//         Uri.parse(ApiServices.baseUrl + ApiServices.get_all_locations),
//         headers: headers,
//       );

//       if (response.statusCode == 200) {
//         final List<dynamic> data = json.decode(response.body);

//         setState(() {
//           locations = data.map((item) => Location.fromJson(item)).toList();
//         });
//       } else {
//         throw Exception(
//             'Failed to load location data. Status code: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('Error fetching location data: $e');
//     }
//   }

//   void _onMapCreated(GoogleMapController controller) {
//     setState(() {
//       _mapController = controller;
//     });
//   }

//   void _updateGraph(LatLng location) async {
//     // Use the selected location (location.latitude, location.longitude)
//     // to fetch data and update the graph using fetchData1() or any other logic
//     await fetchData1();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text("Select the Location :"),
//               CustomDropdown<int>(
//                 value: selectedLocationId,
//                 onChanged: (int? newValue) {
//                   setState(() {
//                     selectedLocationId = newValue;
//                     fetchData1();
//                   });
//                 },
//                 items: locations.map((Location location) {
//                   return DropdownMenuItem<int>(
//                     value: location.locationId,
//                     child: Text(
//                       location.locationName,
//                       style: TextStyle(
//                         fontSize: 14.0,
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ],
//           ),
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Stack(
//                 children: [
//                   GoogleMap(
//                     onMapCreated: _onMapCreated,
//                     onTap: (LatLng latLng) {
//                       _updateGraph(latLng);
//                     },
//                     initialCameraPosition: CameraPosition(
//                       target: LatLng(
//                           37.7749, -122.4194), // Set the initial position
//                       zoom: 10,
//                     ),
//                     // Other properties for GoogleMap widget
//                   ),
//                   Positioned(
//                     top: 10,
//                     left: 10,
//                     child: Container(
//                       width: 200,
//                       height: 200,
//                       color: Colors.grey[200],
//                       child: FutureBuilder<List<List<dynamic>>>(
//                         future: fetchData1(),
//                         builder: (context, snapshot) {
//                           if (snapshot.connectionState ==
//                               ConnectionState.waiting) {
//                             return CircularProgressIndicator();
//                           } else if (snapshot.hasError) {
//                             return Text('Error: ${snapshot.error}');
//                           } else {
//                             try {
//                               return StackedBarChart(data: snapshot.data!);
//                             } catch (e) {
//                               return Text('Error rendering chart: $e');
//                             }
//                           }
//                         },
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<List<List<dynamic>>> fetchData1() async {
//     try {
//       var headers = await ApiServices.getHeaders();
//       var response = await http.get(
//         Uri.parse(
//           ApiServices.baseUrl +
//               ApiServices.get_dashboard_count +
//               '/$selectedLocationId',
//         ),
//         headers: headers,
//       );

//       if (response.statusCode == 200) {
//         final List<dynamic> chartDataList = json.decode(response.body);

//         final processedChartData = chartDataList.map((data) {
//           return [
//             data['appStatus'].toString(),
//             int.parse(data['count'].toString()), // Convert to int
//           ];
//         }).toList();

//         Set<String> allAppStatus =
//             chartDataList.map((data) => data['appStatus'].toString()).toSet();

//         allAppStatus.forEach((status) {
//           if (!processedChartData.any((data) => data[0] == status)) {
//             processedChartData.add([status, 0]);
//           }
//         });

//         processedChartData
//             .sort((a, b) => a[0].toString().compareTo(b[0].toString()));

//         return processedChartData;
//       } else {
//         print('Failed to load data. Status code: ${response.statusCode}');
//         print('Response body: ${response.body}');
//         throw Exception(
//             'Failed to load data. Status code: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('Error fetching data: $e');
//       throw Exception('Error fetching data: $e');
//     }
//   }
// }

// class StackedBarChart extends StatelessWidget {
//   final List<List<dynamic>> data;

//   StackedBarChart({required this.data});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 200,
//       child: StackedBar(data: data),
//     );
//   }
// }

// class StackedBar extends StatefulWidget {
//   final List<List<dynamic>> data;

//   StackedBar({Key? key, required this.data}) : super(key: key);

//   @override
//   _StackedBar createState() => _StackedBar();
// }

// class _StackedBar extends State<StackedBar> {
//   late List<ChartSampleData> _chartData;
//   late TooltipBehavior _tooltipBehavior;

//   final List<Color> barColors = [const Color.fromARGB(255, 243, 198, 132)];

//   @override
//   void initState() {
//     _chartData = getChartData(widget.data);
//     _tooltipBehavior = TooltipBehavior(enable: true);
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     double maxValue = _chartData
//         .map((data) => data.count.toDouble())
//         .reduce((a, b) => a > b ? a : b);
//     double interval = calculateInterval(maxValue);
//     return SafeArea(
//       child: Scaffold(
//         body: SfCartesianChart(
//           legend: Legend(isVisible: true),
//           tooltipBehavior: _tooltipBehavior,
//           series: <StackedBarSeries>[
//             StackedBarSeries<ChartSampleData, String>(
//               dataSource: _chartData,
//               name: '''RFQ Count
// Location Based''',
//               xValueMapper: (ChartSampleData data, _) => data.x,
//               yValueMapper: (ChartSampleData data, _) => data.count.toInt(),
//               color: barColors[0],

//               dataLabelSettings: DataLabelSettings(isVisible: true),
//               width: 0.3, // Adjust the width as needed
//             ),
//           ],
//           primaryXAxis: CategoryAxis(
//             majorGridLines: MajorGridLines(width: 0),
//             labelRotation: -45, // Rotate labels for better visibility
//           ),
//           primaryYAxis: NumericAxis(
//             labelFormat: '{value}',
//             axisLine: AxisLine(width: 0),
//             interval: interval, // Hide Y-axis line for better appearance
//           ),
//         ),
//       ),
//     );
//   }

//   List<ChartSampleData> getChartData(List<List<dynamic>> apiData) {
//     return apiData.map((data) {
//       return ChartSampleData(
//         data[0].toString(),
//         data[1],
//         color: barColors[0],
//       );
//     }).toList();
//   }

//   double calculateInterval(maxValue) {
//     if (maxValue <= 5) {
//       return 1; // Example: If maxValue is less than or equal to 5, set interval to 1
//     } else if (maxValue <= 10) {
//       return 2; // Example: If maxValue is less than or equal to 10, set interval to 2
//     } else {
//       return 5; // Default interval
//     }
//   }
// }

// class ChartSampleData {
//   ChartSampleData(this.x, this.count, {required this.color});
//   final String x;
//   final int count;
//   final Color color;
// }