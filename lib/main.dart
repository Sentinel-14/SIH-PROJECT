
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:fl_chart/fl_chart.dart';


void main() {
  runApp(MaterialApp(
    title: 'RTRWH & AR Assessment',
    theme: ThemeData(primarySwatch: Colors.blue),
    home: HomeScreen(),
  ));
}


class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  double _mapZoom = 4.5;
  LatLng _mapCenter = LatLng(22.9734, 78.6569);
  String _badge = '';
  
  void _shareResults() {
    // Placeholder for share logic. Integrate share_plus for real sharing.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Share feature coming soon!')),
    );
  }
  // Groundwater depth info by state/district (sample data, expand as needed)
  final Map<String, Map<String, String>> stateDistrictGroundwaterDepth = {
    'Maharashtra': {
      'Mumbai City': '10-15 m',
      'Pune': '15-20 m',
      'Nagpur': '20-25 m',
    },
    'Delhi': {
      'New Delhi': '25-30 m',
    },
    'West Bengal': {
      'Kolkata': '5-10 m',
    },
    // Add more states/districts as needed
  };
  // Principal aquifer info by state/district (sample data, expand as needed)
  final Map<String, Map<String, String>> stateDistrictAquiferData = {
    'Maharashtra': {
      'Mumbai City': 'Basalt (Deccan Trap)',
      'Pune': 'Basalt (Deccan Trap)',
      'Nagpur': 'Sandstone',
    },
    'Delhi': {
      'New Delhi': 'Alluvium',
    },
    'West Bengal': {
      'Kolkata': 'Alluvium',
    },
    // Add more states/districts as needed
  };
  String _selectedUnit = 'Meters';
  // Sample monthly rainfall data for demonstration (mm)
  final Map<String, List<double>> sampleMonthlyRainfall = {
    'Mumbai City': [10, 15, 20, 30, 200, 600, 800, 700, 400, 100, 30, 15],
    'Pune': [5, 10, 15, 25, 150, 400, 500, 450, 250, 80, 20, 10],
    'Nagpur': [2, 5, 10, 20, 100, 250, 300, 280, 150, 40, 10, 5],
    'New Delhi': [5, 7, 10, 15, 60, 120, 150, 140, 80, 20, 8, 6],
    'Kolkata': [15, 20, 30, 50, 250, 500, 700, 650, 350, 90, 25, 18],
  };
  // Example coordinates for some districts (expand as needed)
  final Map<String, Map<String, LatLng>> districtCoordinates = {
    'Maharashtra': {
      'Mumbai City': LatLng(19.0760, 72.8777),
      'Pune': LatLng(18.5204, 73.8567),
      'Nagpur': LatLng(21.1458, 79.0882),
    },
    'Delhi': {
      'New Delhi': LatLng(28.6139, 77.2090),
    },
    'West Bengal': {
      'Kolkata': LatLng(22.5726, 88.3639),
    },
    // Add more states/districts as needed
  };

  String? _popupText;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _runoffController = TextEditingController();

  String _result = '';

  final Map<String, Map<String, double>> stateDistrictRainfallData = {
    // Andaman & Nicobar Islands
    'Andaman & Nicobar Islands': {
      'Nicobar': 953.3,
      'North & Middle Andaman': 1957.0,
      'South Andaman': 1603.9,
    },
    // Arunachal Pradesh
    'Arunachal Pradesh': {
      'Anjaw': 412.5,
      'Changlang': 1055.2,
      'Dibang Valley': 970.0,
      'East Kameng': 799.6,
      'East Siang': 1043.7,
      'Kurung Kumey': 1096.3,
      'Lohit': 859.6,
      'Lower Dibang Valley': 1851.4,
      'Lower Subansiri': 514.8,
      'Papumpare': 1674.3,
      'Tawang': 1000.1,
      'Tirap': 1183.4,
      'Upper Siang': 816.2,
      'Upper Subansiri': 849.9,
      'West Kameng': 686.0,
      'West Siang': 711.3,
    },
    // Assam
    'Assam': {
      'Bajali': 758.5,
      'Baksa': 876.7,
      'Barpeta': 940.6,
      'Biswanath': 867.8,
      'Bongaigaon': 1148.8,
      'Cachar': 1630.2,
      'Charaideo': 1415.0,
      'Chirang': 1364.5,
      'Darrang': 587.6,
      'Dhemaji': 1190.0,
      'Dhubri': 1033.4,
      'Dibrugarh': 945.1,
      'Dima Hasao': 694.5,
      'Goalpara': 1075.9,
      'Golaghat': 841.4,
      'Hailakandi': 1373.3,
      'Hojai': 766.6,
      'Jorhat': 1054.0,
      'Kamrup (Rural)': 697.9,
      'Kamrup Metro.': 679.5,
      'Karbi Anglong': 504.4,
      'Kokrajhar': 1637.5,
      'Lakhimpur': 1721.7,
      'Majuli': 965.8,
      'Morigaon': 938.1,
      'Nagaon': 704.0,
      'Nalbari': 803.2,
      'Sibsagar': 804.6,
      'Sonitpur': 1003.5,
      'South Salmara': 1919.9,
      'Sribhumi': 1800.2,
      'Tamulpur': 734.4,
      'Tinsukia': 898.8,
      'Udalguri': 1058.1,
      'West Karbi Anglong': 586.7,
    },
    // Delhi
    'Delhi': {
      'Central Delhi': 945.3,
      'East Delhi': 851.4,
      'New Delhi': 609.4,
      'North Delhi': 529.9,
      'North East Delhi': 880.7,
      'North West Delhi': 387.6,
      'South Delhi': 543.3,
      'South East Delhi': 792.4,
      'South West Delhi': 787.1,
      'West Delhi': 617.8,
    },
    // West Bengal
    'West Bengal': {
      'Alipurduar': 2244.1,
      'Bankura': 1532.8,
      'Birbhum': 1091.8,
      'Cooch Behar': 1866.8,
      'Darjeeling': 1852.8,
      'Hooghly': 830.9,
      'Howrah': 1326.0,
      'Jalpaiguri': 2094.0,
      'Jhargram': 981.4,
      'Kalimpong': 2048.7,
      'Kolkata': 1341.5,
      'Malda': 884.7,
      'Murshidabad': 917.5,
      'Nadia': 838.2,
      'North Dinajpur': 756.1,
      'Paschim Bardhaman': 1118.9,
      'Purba Bardhaman': 1237.6,
      'South Dinajpur': 1045.7,
      'South 24 Parganas': 1364.9,
      'West Midnapore': 1041.2,
      // ...add all other districts
    },
    // Maharashtra
    'Maharashtra': {
      'Mumbai City': 1883.1,
      'Mumbai Suburban': 2828.1,
      'Palghar': 2734.3,
      'Raigad': 3314.0,
      'Ratnagiri': 3415.7,
      'Sindhudurg': 2934.8,
      'Thane': 2440.9,
      // ...add all other districts
    },
    // ...continue for all other states and districts from your data
  };

  String _selectedState = 'Maharashtra';
  String _selectedDistrict = 'Mumbai City';

  void _calculateArea() {
    if (_lengthController.text.isNotEmpty && _widthController.text.isNotEmpty) {
      double length = double.parse(_lengthController.text);
      double width = double.parse(_widthController.text);
      double area = length * width;
      _areaController.text = area.toStringAsFixed(2);
      setState(() {
  String areaUnit = _selectedUnit == 'Meters' ? 'm²' : 'ft²';
  _result = 'Calculated Area: ${area.toStringAsFixed(2)} $areaUnit';
  _areaController.text = area.toStringAsFixed(2);
      });
    }
  }

  void _calculateHarvestWithDistrict() {
    if (_formKey.currentState!.validate()) {
      double length = double.parse(_lengthController.text);
      double width = double.parse(_widthController.text);
      // Convert to meters if user selected feet
      if (_selectedUnit == 'Feet') {
        length = length * 0.3048;
        width = width * 0.3048;
      }
      double area = length * width;
      double rainfall = stateDistrictRainfallData[_selectedState]?[_selectedDistrict] ?? 0.0;
      double runoff = double.parse(_runoffController.text);
      double volume = area * rainfall * runoff * 0.001;

      // Project cost estimation logic
      double cost;
      if (volume < 10) {
        cost = 5000 + volume * 200; // Small tank base + per m³
      } else if (volume < 30) {
        cost = 12000 + volume * 180; // Medium tank base + per m³
      } else {
        cost = 25000 + volume * 150; // Large tank base + per m³
      }
      String costOptimization = 'To optimize cost, use local materials, simple filtration, and avoid over-sizing the tank.';

      // Personalized recommendation logic
      String tankSizeRecommendation;
      String methodRecommendation;
      if (volume < 10) {
        tankSizeRecommendation = 'Small tank (PVC, 1000-2000L)';
        methodRecommendation = 'Simple rooftop collection with direct storage.';
      } else if (volume < 30) {
        tankSizeRecommendation = 'Medium tank (Ferrocement, 3000-5000L)';
        methodRecommendation = 'Rooftop collection with first-flush and filter.';
      } else {
        tankSizeRecommendation = 'Large tank (Modular, >5000L) or underground recharge pit.';
        methodRecommendation = 'Advanced system with filtration, overflow, and groundwater recharge.';
      }

      // Water savings and environmental impact
      double waterSavingsLitres = volume * 1000; // m³ to litres
      double carbonReductionKg = volume * 0.3; // 0.3 kg CO2 saved per m³ (example value)

      // Recommended recharge structure logic
      String rechargeStructure;
      String rechargeDimensions;
      if (volume < 10) {
        rechargeStructure = 'Recharge Pit';
        rechargeDimensions = '1m x 1m x 1.5m';
      } else if (volume < 30) {
        rechargeStructure = 'Recharge Trench';
        rechargeDimensions = '5m x 1m x 1.5m';
      } else {
        rechargeStructure = 'Recharge Shaft';
        rechargeDimensions = 'Depth 10-15m, Diameter 0.5-1m';
      }

      // Cost-benefit analysis
      double waterValue = waterSavingsLitres * 0.01; // Rs. 0.01 per litre (Rs. 10 per 1000L)
      double paybackYears = cost / waterValue;

      setState(() {
        _areaController.text = area.toStringAsFixed(2);
        String aquifer = stateDistrictAquiferData[_selectedState]?[_selectedDistrict] ?? 'Unknown';
        String groundwaterDepth = stateDistrictGroundwaterDepth[_selectedState]?[_selectedDistrict] ?? 'Unknown';
        _result = 'Estimated Rainwater Harvest: ${volume.toStringAsFixed(2)} m³\n'
          'State: $_selectedState, District: $_selectedDistrict\n'
          'Principal Aquifer: $aquifer\n'
          'Groundwater Depth: $groundwaterDepth\n'
          'Annual Rainfall: ${rainfall} mm\n\n'
          'Recommended Tank Size: $tankSizeRecommendation\n'
          'Recommended Method: $methodRecommendation\n\n'
          'Recommended Recharge Structure: $rechargeStructure\n'
          'Structure Dimensions: $rechargeDimensions\n\n'
          'Yearly Water Savings: ${waterSavingsLitres.toStringAsFixed(0)} litres\n'
          'Estimated Carbon Footprint Reduction: ${carbonReductionKg.toStringAsFixed(1)} kg CO₂\n\n'
          'Estimated Project Cost: ₹${cost.toStringAsFixed(0)}\n'
          'Cost Optimization Tip: $costOptimization\n'
          'Cost-Benefit Analysis: Payback period ≈ ${paybackYears.toStringAsFixed(1)} years';
        // Gamification: badge for high water savings
        _badge = waterSavingsLitres > 100000
          ? '🏅 Water Saver Badge: You are making a big impact!'
          : '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('RTRWH & AR Assessment')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rainwater Harvesting & Aquifer Recharge Calculator',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Estimate your annual rainwater harvesting potential and get recommendations for aquifer recharge structures based on your location.',
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Interactive Map: Tap a marker to select your district and view rainfall data.',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
            ),
            SizedBox(height: 4),
            // Interactive Map
            SizedBox(
              height: 300,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _mapCenter,
                      initialZoom: _mapZoom,
                      minZoom: 3.5,
                      maxZoom: 18.0,
                      onPositionChanged: (pos, hasGesture) {
                        setState(() {
                          _mapZoom = pos.zoom ?? _mapZoom;
                          _mapCenter = pos.center ?? _mapCenter;
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.app',
                      ),
                      MarkerLayer(
                        markers: [
                          for (var stateKey in districtCoordinates.keys)
                            for (var districtKey in districtCoordinates[stateKey]!.keys)
                              Marker(
                                point: districtCoordinates[stateKey]![districtKey]!,
                                width: 40,
                                height: 40,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedState = stateKey;
                                      _selectedDistrict = districtKey;
                                      double rainfall = stateDistrictRainfallData[stateKey]?[districtKey] ?? 0.0;
                                      _popupText = '$districtKey, $stateKey\nRainfall: ${rainfall} mm';
                                    });
                                  },
                                  child: Icon(
                                    Icons.location_on,
                                    color: (_selectedState == stateKey && _selectedDistrict == districtKey)
                                      ? Colors.blue
                                      : Colors.red,
                                    size: 40,
                                  ),
                                ),
                              ),
                        ],
                      ),
                      if (_popupText != null)
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(_popupText!, style: TextStyle(fontSize: 16)),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Column(
                      children: [
                        FloatingActionButton(
                          heroTag: 'zoomIn',
                          mini: true,
                          child: Icon(Icons.add),
                          onPressed: () {
                            double newZoom = (_mapZoom + 1).clamp(3.5, 18.0);
                            _mapController.move(_mapCenter, newZoom);
                          },
                        ),
                        SizedBox(height: 8),
                        FloatingActionButton(
                          heroTag: 'zoomOut',
                          mini: true,
                          child: Icon(Icons.remove),
                          onPressed: () {
                            double newZoom = (_mapZoom - 1).clamp(3.5, 18.0);
                            _mapController.move(_mapCenter, newZoom);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(
                'Rainfall Trend Graph: Visualize monthly rainfall patterns for your selected district.',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
            ),
            SizedBox(
              height: 120,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: sampleMonthlyRainfall[_selectedDistrict] != null
                    ? LineChart(
                        LineChartData(
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: true),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  const months = [
                                    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
                                  ];
                                  return Text(months[value.toInt() % 12], style: TextStyle(fontSize: 10));
                                },
                              ),
                            ),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: [
                                for (int i = 0; i < sampleMonthlyRainfall[_selectedDistrict]!.length; i++)
                                  FlSpot(i.toDouble(), sampleMonthlyRainfall[_selectedDistrict]![i]),
                              ],
                              isCurved: true,
                              color: Colors.blue,
                              barWidth: 3,
                              dotData: FlDotData(show: false),
                            ),
                          ],
                          gridData: FlGridData(show: true),
                          borderData: FlBorderData(show: true),
                        ),
                      )
                    : Center(child: Text('No trend data available for $_selectedDistrict')),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedUnit,
                            decoration: InputDecoration(labelText: 'Unit'),
                            items: ['Meters', 'Feet'].map((unit) {
                              return DropdownMenuItem<String>(
                                value: unit,
                                child: Text(unit),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedUnit = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    TextFormField(
                      controller: _lengthController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'Roof Length (${_selectedUnit == 'Meters' ? 'm' : 'ft'})'),
                      validator: (value) => value!.isEmpty ? 'Enter length' : null,
                      onChanged: (value) => _calculateArea(),
                    ),
                    TextFormField(
                      controller: _widthController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'Roof Width (${_selectedUnit == 'Meters' ? 'm' : 'ft'})'),
                      validator: (value) => value!.isEmpty ? 'Enter width' : null,
                      onChanged: (value) => _calculateArea(),
                    ),
                    TextFormField(
                      controller: _areaController,
                      readOnly: true,
                      decoration: InputDecoration(labelText: 'Calculated Area (${_selectedUnit == 'Meters' ? 'm²' : 'ft²'})'),
                    ),
                    DropdownButtonFormField<String>(
                      value: _selectedState,
                      decoration: InputDecoration(labelText: 'Select State'),
                      items: stateDistrictRainfallData.keys.map((state) {
                        return DropdownMenuItem<String>(
                          value: state,
                          child: Text(state),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedState = value!;
                          // Reset district to first in new state
                          _selectedDistrict = stateDistrictRainfallData[_selectedState]!.keys.first;
                          _popupText = null;
                        });
                      },
                    ),
                    DropdownButtonFormField<String>(
                      value: _selectedDistrict,
                      decoration: InputDecoration(labelText: 'Select District'),
                      items: stateDistrictRainfallData[_selectedState]!.keys.map((district) {
                        return DropdownMenuItem<String>(
                          value: district,
                          child: Text(district),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedDistrict = value!;
                          _popupText = null;
                        });
                      },
                    ),
                    TextFormField(
                      controller: _runoffController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'Runoff Coefficient (0-1)'),
                      validator: (value) => value!.isEmpty ? 'Enter coefficient' : null,
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _calculateHarvestWithDistrict,
                      child: Text('Calculate Harvest'),
                    ),
                    SizedBox(height: 20),
                    Text(_result, style: TextStyle(fontSize: 18)),
                    SizedBox(height: 10),
                    ElevatedButton.icon(
                      icon: Icon(Icons.share),
                      label: Text('Share Results'),
                      onPressed: _shareResults,
                    ),
                    if (_badge.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(_badge, style: TextStyle(fontSize: 18, color: Colors.orange, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

