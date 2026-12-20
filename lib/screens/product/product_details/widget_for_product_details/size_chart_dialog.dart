
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data_model/product_details_response.dart';
import '../../../../my_theme.dart';

class SizeChartDialog extends StatefulWidget {
  final SizeChart sizeChart;

  const SizeChartDialog({
    super.key,
    required this.sizeChart,
  });

  @override
  State<SizeChartDialog> createState() =>
      _SizeChartDialogState();
}

class _SizeChartDialogState
    extends State<SizeChartDialog> {

  final ScrollController _tableScrollController =
  ScrollController();

  bool showRightArrow = false;
  bool isInch = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      checkTableOverflow();
    });

    _tableScrollController.addListener(() {

      final max = _tableScrollController
          .position
          .maxScrollExtent;

      final current =
          _tableScrollController.offset;

      setState(() {
        showRightArrow = current < max;
      });
    });
  }

  void checkTableOverflow() {

    if (!_tableScrollController.hasClients) {
      return;
    }

    final max = _tableScrollController
        .position
        .maxScrollExtent;

    setState(() {
      showRightArrow = max > 0;
    });
  }

  @override
  void dispose() {
    _tableScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 24.h,
      ),

      backgroundColor: Colors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
      ),

      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * .82,
        ),

        padding: EdgeInsets.all(16.r),

        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,

            children: [

              /// TITLE + CLOSE
              Row(
                children: [

                  Expanded(
                    child: Text(
                      widget.sizeChart.title ?? "",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight:
                        FontWeight.bold,
                        color: MyTheme.pencilBlack,
                      ),
                    ),
                  ),

                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },

                    child: Icon(
                      Icons.close,
                      size: 20.sp,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 14.h),

              /// FIT TYPE
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: MyTheme.pencilBlack,
                    fontSize: 12.sp,
                  ),

                  children: [

                    TextSpan(
                      text: "Fit Type: ",
                      style: TextStyle(
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    TextSpan(
                      text:
                      widget.sizeChart.fitType ??
                          "",
                    ),
                  ],
                ),
              ),

              SizedBox(height: 5.h),

              /// STRETCH TYPE
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: MyTheme.pencilBlack,
                    fontSize: 12.sp,
                  ),

                  children: [

                    TextSpan(
                      text: "Stretch Type: ",
                      style: TextStyle(
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    TextSpan(
                      text: widget
                          .sizeChart
                          .stretchType ??
                          "",
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16.h),

              /// UNIT TOGGLE
              Row(
                children: [

                  Expanded(
                    child: InkWell(
                      borderRadius:
                      BorderRadius.circular(10.r),

                      onTap: () {
                        setState(() {
                          isInch = true;
                        });
                      },

                      child: AnimatedContainer(
                        duration:
                        const Duration(
                          milliseconds: 250,
                        ),

                        height: 42.h,

                        decoration: BoxDecoration(
                          color: isInch
                              ? MyTheme.pencilBlack
                              : Colors.white,

                          borderRadius:
                          BorderRadius.circular(
                            10.r,
                          ),

                          border: Border.all(
                            color:
                            MyTheme.pencilBlack,
                          ),
                        ),

                        child: Center(
                          child: Text(
                            "Inches",
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: isInch
                                  ? Colors.white
                                  : MyTheme.pencilBlack,
                              fontWeight:
                              FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 10.w),

                  Expanded(
                    child: InkWell(
                      borderRadius:
                      BorderRadius.circular(10.r),

                      onTap: () {
                        setState(() {
                          isInch = false;
                        });
                      },

                      child: AnimatedContainer(
                        duration:
                        const Duration(
                          milliseconds: 250,
                        ),

                        height: 42.h,

                        decoration: BoxDecoration(
                          color: !isInch
                              ? MyTheme.pencilBlack
                              : Colors.white,

                          borderRadius:
                          BorderRadius.circular(
                            10.r,
                          ),

                          border: Border.all(
                            color:
                            MyTheme.pencilBlack,
                          ),
                        ),

                        child: Center(
                          child: Text(
                            "Centimeter",
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: !isInch
                                  ? Colors.white
                                  : MyTheme.pencilBlack,
                              fontWeight:
                              FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 18.h),

              /// TABLE
              Stack(
                alignment: Alignment.centerRight,

                children: [

                  SingleChildScrollView(
                    controller:
                    _tableScrollController,

                    scrollDirection:
                    Axis.horizontal,

                    physics:
                    const BouncingScrollPhysics(),

                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth:
                        MediaQuery.of(context)
                            .size
                            .width -
                            72.w,
                      ),

                      child: Theme(
                        data: Theme.of(context)
                            .copyWith(
                          dividerColor:
                          Colors.grey.shade300,
                        ),

                        child: DataTable(

                          headingRowHeight: 42.h,
                          dataRowMinHeight: 42.h,
                          dataRowMaxHeight: 46.h,

                          columnSpacing: 24.w,
                          horizontalMargin: 10.w,

                          headingTextStyle: TextStyle(
                            fontSize: 12.sp,
                            fontWeight:
                            FontWeight.w600,
                            color:
                            MyTheme.pencilBlack,
                          ),

                          dataTextStyle: TextStyle(
                            fontSize: 12.sp,
                            color:
                            MyTheme.pencilBlack,
                          ),

                          columns: [

                            DataColumn(
                              label: Expanded(
                                child: Center(
                                  child: Text(
                                    "Measurement",
                                    textAlign:
                                    TextAlign.center,
                                  ),
                                ),
                              ),
                            ),

                            ...widget
                                .sizeChart
                                .columns!
                                .map(
                                  (e) => DataColumn(
                                label: Expanded(
                                  child: Center(
                                    child: Text(
                                      e,
                                      textAlign:
                                      TextAlign
                                          .center,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],

                          rows: (isInch
                              ? widget.sizeChart.rows
                              ?.first.inch?.keys
                              : widget.sizeChart.rows
                              ?.first.cm?.keys
                          )?.map((size) {

                            return DataRow(
                              cells: [

                                /// SIZE NAME
                                DataCell(
                                  Center(
                                    child: Text(
                                      size,
                                      textAlign:
                                      TextAlign.center,
                                    ),
                                  ),
                                ),

                                /// VALUES
                                ...widget
                                    .sizeChart
                                    .columns!
                                    .map((column) {

                                  final rowData = widget
                                      .sizeChart.rows!
                                      .firstWhere(
                                        (e) =>
                                    (e.measurement ??
                                        "") ==
                                        column,
                                  );

                                  final value = (isInch
                                      ? rowData.inch
                                      : rowData.cm)?[
                                  size];

                                  return DataCell(
                                    Center(
                                      child: Text(
                                        "$value",
                                        textAlign:
                                        TextAlign.center,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ],
                            );
                          }).toList() ??
                              [],
                        ),
                      ),
                    ),
                  ),

                  /// RIGHT FADE + ARROW
                  if (showRightArrow)
                    Positioned(
                      right: 0,

                      child: IgnorePointer(
                        child: Container(
                          width: 36.w,
                          height: 160.h,

                          decoration:
                          BoxDecoration(
                            gradient:
                            LinearGradient(
                              begin:
                              Alignment
                                  .centerLeft,

                              end:
                              Alignment
                                  .centerRight,

                              colors: [
                                Colors.white
                                    .withValues(
                                  alpha: 0,
                                ),

                                Colors.white,
                              ],
                            ),
                          ),

                          child: Align(
                            alignment:
                            Alignment
                                .centerRight,

                            child: Icon(
                              Icons
                                  .arrow_forward_ios,

                              size: 15.sp,

                              color:
                              Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              SizedBox(height: 18.h),

              /// DESCRIPTION
              Text(
                "Description",
                style: TextStyle(
                  fontWeight:
                  FontWeight.bold,
                  fontSize: 13.sp,
                  color: MyTheme.pencilBlack,
                ),
              ),

              SizedBox(height: 6.h),

              Text(
                widget.sizeChart.description ??
                    "",

                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}