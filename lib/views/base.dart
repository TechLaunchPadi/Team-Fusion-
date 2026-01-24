import 'dart:async';

import 'package:fertility_tracker/controller/base.vm.dart';
import 'package:fertility_tracker/resources/events.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:flutter/material.dart';

import 'package:fertility_tracker/data/https.dart';

import 'package:provider/provider.dart';
import '../utils/widget_extensions.dart';
import '../utils/no_network_widget.dart';

import '../resources/colors.dart';
//import 'package:lottie/src/lottie.dart';

// the base view controls all the states of all the UIs
class BaseView<T extends BaseViewModel> extends StatefulWidget {
  final Widget Function(BuildContext context, T model, Widget? child)? builder;
  final Function(T)? onModelReady;
  final Function(T, ApplicationEvent)? onListenForEvent;
  final Function(T)? onModelDispose;
  final Color color;
  final bool autoDispose;
  final bool showLoader;
  const BaseView({
    super.key,
    this.builder,
    this.onModelReady,
    this.onListenForEvent,
    this.color = AppColors.white,
    this.onModelDispose,
    this.autoDispose = true,
    this.showLoader = true,
  });

  @override
  _BaseViewState<T> createState() => _BaseViewState<T>();
}

class _BaseViewState<T extends BaseViewModel> extends State<BaseView<T>> {
  T model = getIt<T>();

  StreamSubscription? subscription;

  @override
  void initState() {
    super.initState();
    if (widget.onModelReady != null) {
      widget.onModelReady!(model);
    }
    listenForEvents();

    //model.syncToCart();
  }

  listenForEvents() {
    subscription = userServices.cache.eventBus!.on<ApplicationEvent>().listen(
      (event) {
        if (event.type == "network_error") {
          model.setNetworkError(true);
        }
        if (widget.onListenForEvent != null) {
          widget.onListenForEvent!(model, event);
        }
      },
      onError: (e) {
        debugPrint(e.toString());
      },
      onDone: () => debugPrint("done with bus"),
    );
  }

  @override
  void dispose() {
    if (subscription != null) {
      subscription!.cancel();
    }
    if (widget.onModelDispose != null) {
      widget.onModelDispose!(model);
    }
    if (!model.isDisposed && widget.autoDispose) {
      model.dispose(); // Manually dispose since Provider.value doesn't do it
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<T>.value(
      value: model,
      child: Consumer<T>(
        builder: (context, model, __) => Stack(
          children: [
            widget.builder!.call(context, model, __),
            if (model.hasNetworkError)
              NoNetworkWidget(
                onRetry: () {
                  model.setNetworkError(false);
                  if (widget.onModelReady != null) {
                    widget.onModelReady!(model);
                  }
                },
              ),
            if (model.isLoading && widget.showLoader)
              Stack(
                children: [
                  SizedBox(
                    width: width(context),
                    height: height(context),
                    child: ModalBarrier(
                      color: Colors.black12.withOpacity(.5),
                      dismissible: false,
                    ),
                  ),
                  const Center(
                    child: CircularProgressIndicator.adaptive(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.fertilebutton,
                      ),
                    ),
                  ),
                ],
              ),
            // ShimmerUser()
          ],
        ),
      ),
    );
  }
}
