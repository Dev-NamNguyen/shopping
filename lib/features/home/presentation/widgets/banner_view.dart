import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class BannerView extends StatelessWidget {
  const BannerView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> bannerImages = [
      "https://cdn.shopvnb.com/img/1920x640/uploads/slider/65z3ltd-launch-website_1695177820.webp",
      "https://cdn.shopvnb.com/img/768x0/uploads/slider/ynx-eclp-banner_1695178004.webp",
      "https://cdn.shopvnb.com/img/768x0/uploads/slider/1000z-launch-website-banner_1695177885.webp",
      "https://cdn.shopvnb.com/img/1920x640/uploads/slider/thiet-ke-chua-co-ten-12_1727137763.webp",
    ];

    return CarouselSlider(
      carouselController: CarouselSliderController(),
      items: bannerImages.map((imageUrl) {
        return Container(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            height: 160,
            decoration: BoxDecoration(
              color: Colors.green.shade600,
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: NetworkImage(imageUrl),
                fit: BoxFit.cover,
              ),
            ));
      }).toList(),
      options: CarouselOptions(
        height: 180.0,
        enlargeCenterPage: true,
        autoPlay: true,
        aspectRatio: 16 / 9,
        autoPlayCurve: Curves.fastOutSlowIn,
        enableInfiniteScroll: true,
        autoPlayAnimationDuration: const Duration(milliseconds: 1200),
        viewportFraction: 1.0,
      ),
    );
  }
}
