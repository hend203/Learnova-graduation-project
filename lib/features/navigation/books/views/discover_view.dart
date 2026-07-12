import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:learnova/features/navigation/books/presentation/cubits/books_cubit.dart';
import 'package:learnova/features/navigation/books/presentation/cubits/books_state.dart';

import 'widgets/categories_section.dart';
import 'widgets/charts_section.dart';
import 'widgets/books_horizontal_section.dart';
 
class DiscoverView extends StatefulWidget {
  const DiscoverView({super.key});
 
  @override
  State<DiscoverView> createState() => _DiscoverViewState();
}
 
class _DiscoverViewState extends State<DiscoverView> {
  @override
  void initState() {
    super.initState();
    context.read<BooksCubit>().loadDiscover();
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: BlocBuilder<BooksCubit, BooksState>(
          builder: (context, state) {
            if (state is BooksLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }
 
            if (state is BooksFailure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.redAccent, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage,
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<BooksCubit>().loadDiscover(),
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              );
            }
 
            if (state is DiscoverSuccess) {
              return CustomScrollView(
                slivers: [
                  // ─── Categories ──────────────────────
                  SliverToBoxAdapter(
                    child: CategoriesSection(
                      categories: state.categories,
                    ),
                  ),
 
                  // ─── Charts ──────────────────────────
                  const SliverToBoxAdapter(
                    child: ChartsSection(),
                  ),
 
                  // ─── New Release ─────────────────────
                  SliverToBoxAdapter(
                    child: BooksHorizontalSection(
                      title: 'New Release',
                      books: state.newReleaseBooks,
                      onSeeAll: () {},
                    ),
                  ),
 
                  // ─── Top Trending ─────────────────────
                  SliverToBoxAdapter(
                    child: BooksHorizontalSection(
                      title: 'Top Trending',
                      books: state.trendingBooks,
                      onSeeAll: () {},
                    ),
                  ),
 
                  // ─── Editor's Pick ────────────────────
                  SliverToBoxAdapter(
                    child: BooksHorizontalSection(
                      title: "Editor's Pick",
                      books: state.editorPickBooks,
                      onSeeAll: () {},
                    ),
                  ),
 
                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              );
            }
 
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
 