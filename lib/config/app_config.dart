class AppConfig {
  static String supabaseUrl = 'https://ahvdyhhrzzsvboynktng.supabase.co';
  static String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFodmR5aGhyenpzdmJveW5rdG5nIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE1NTcxNzUsImV4cCI6MjA5NzEzMzE3NX0.cGFRuiukaoA7GIasCqhggjCn5Jpu49aHSqSSBQfYny0';
  static String storageBucket = 'payment-photos';
  static String get storageUrl => '$supabaseUrl/storage/v1/object/public/$storageBucket';
}
