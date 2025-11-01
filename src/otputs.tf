output "bucket_name" {
  description = "Имя бакета"
  value       = yandex_storage_bucket.bucket.bucket
}

output "picture_url" {
  description = "Публичный URL картинки"
  value       = local.object_url
}