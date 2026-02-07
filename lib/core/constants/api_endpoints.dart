class ApiEndpoints {
  static const String baseUrl = 'https://dummyjson.com';

  static const String login = '/auth/login';
  static const String posts = '/posts';
  static String postById(int id) => '/posts/$id';
  static String postsByUser(int userId) => '/posts/user/$userId';
  static const String addPost = '/posts/add';
}

