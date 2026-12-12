package com.facebook.proguard.annotations

@Retention(AnnotationRetention.BINARY)
@Target(
  AnnotationTarget.CLASS, AnnotationTarget.FIELD, AnnotationTarget.FUNCTION, AnnotationTarget.PROPERTY,
  AnnotationTarget.PROPERTY_GETTER, AnnotationTarget.PROPERTY_SETTER, AnnotationTarget.CONSTRUCTOR,
  AnnotationTarget.VALUE_PARAMETER,
)
annotation class DoNotStrip
