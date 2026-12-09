sealed class SearchEvent {
  const SearchEvent();
}

final class SearchTermsChanged extends SearchEvent {
  const SearchTermsChanged(this.terms);

  final String terms;
}

final class SearchPageRequested extends SearchEvent {
  const SearchPageRequested(this.page);

  final int page;
}
