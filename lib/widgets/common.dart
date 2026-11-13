import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String money(Object? value) => 'LKR ${NumberFormat('#,##0').format((value as num?) ?? 0)}';
String prettyDate(String value) {
  try { return DateFormat('EEE, dd MMM yyyy').format(DateTime.parse(value)); } catch (_) { return value; }
}
Widget sectionTitle(String title, {String? subtitle}) => Padding(
  padding: const EdgeInsets.only(top:8,bottom:12),
  child: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w800)),
    if(subtitle!=null) Text(subtitle,style:const TextStyle(color:Colors.black54,fontSize:12)),
  ]),
);
Widget emptyState(String title,String detail) => Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
  const Icon(Icons.event_note_outlined,size:48,color:Colors.black38),
  const SizedBox(height:12),Text(title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
  const SizedBox(height:6),Text(detail,textAlign:TextAlign.center,style:const TextStyle(color:Colors.black54)),
])));
