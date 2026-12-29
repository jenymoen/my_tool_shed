// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Mi Caja de Herramientas';

  @override
  String get dashboard => 'Panel de Control';

  @override
  String get allTools => 'Todas las Herramientas';

  @override
  String get community => 'Comunidad';

  @override
  String get communityTitle => 'Comunidad';

  @override
  String get profile => 'Perfil';

  @override
  String get myProfile => 'Mi Perfil';

  @override
  String get settings => 'Configuración';

  @override
  String get logout => 'Cerrar Sesión';

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'Aceptar';

  @override
  String get done => 'Hecho';

  @override
  String get save => 'Guardar';

  @override
  String get saveChanges => 'Guardar Cambios';

  @override
  String get add => 'Añadir';

  @override
  String get edit => 'Editar';

  @override
  String get delete => 'Eliminar';

  @override
  String get remove => 'Quitar';

  @override
  String get retry => 'Reintentar';

  @override
  String get dismiss => 'Cerrar';

  @override
  String get submit => 'Enviar';

  @override
  String get language => 'Idioma';

  @override
  String get english => 'Inglés';

  @override
  String get spanish => 'Español';

  @override
  String get french => 'Francés';

  @override
  String get norwegian => 'Noruego';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get signUp => 'Registrarse';

  @override
  String get email => 'Correo Electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get resetPassword => 'Restablecer contraseña';

  @override
  String get sendResetLink => 'Enviar enlace de restablecimiento';

  @override
  String get passwordResetEmailSent =>
      'Se ha enviado un correo para restablecer la contraseña. Revisa tu bandeja de entrada.';

  @override
  String get signInWithGoogle => 'Iniciar sesión con Google';

  @override
  String get enterValidEmail => 'Ingresa un correo electrónico válido';

  @override
  String get enterPassword => 'Ingresa tu contraseña';

  @override
  String get passwordMinLength =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get googleSignInCancelled =>
      'El inicio de sesión con Google fue cancelado.';

  @override
  String get borrowTool => 'Prestar Herramienta';

  @override
  String get returnTool => 'Devolver Herramienta';

  @override
  String get selectToolToBorrow => 'Seleccionar Herramienta para Prestar';

  @override
  String get borrowerName => 'Nombre del Prestatario';

  @override
  String get phoneNumber => 'Número de Teléfono';

  @override
  String get startDate => 'Fecha de Inicio';

  @override
  String get returnDate => 'Fecha de Devolución';

  @override
  String get endDate => 'Fecha de Fin';

  @override
  String get selectDate => 'Seleccionar Fecha';

  @override
  String get selectStartDate => 'Seleccionar fecha de inicio';

  @override
  String get selectReturnDate => 'Seleccionar fecha de devolución';

  @override
  String get enterBorrowerManually => 'Ingresar prestatario manualmente';

  @override
  String get chooseCommunityMember => 'Elegir un miembro de la comunidad';

  @override
  String get enterBorrowerName => 'Ingrese el nombre del prestatario';

  @override
  String get enterBorrowerPhone => 'Ingrese el teléfono del prestatario';

  @override
  String get enterBorrowerEmail => 'Ingrese el correo del prestatario';

  @override
  String get borrowNotes => 'Notas de Préstamo';

  @override
  String get returnNotes => 'Notas de Devolución';

  @override
  String get addBorrowNotes => 'Agregar notas sobre el préstamo';

  @override
  String get addReturnNotes => 'Agregar notas sobre la devolución';

  @override
  String get viewBorrowHistory => 'Ver Historial de Préstamos';

  @override
  String get markAsBorrowed => 'Marcar como Prestado';

  @override
  String get markAsReturned => 'Marcar como Devuelto';

  @override
  String get noToolsYet => 'Aún no hay herramientas. ¡Agrega algunas!';

  @override
  String get noToolsAvailable => 'No hay herramientas prestadas actualmente.';

  @override
  String get allToolsBorrowedOrEmpty =>
      'Todas tus herramientas están prestadas actualmente o aún no has agregado ninguna.';

  @override
  String get overdue => 'Vencido';

  @override
  String get dueSoon => 'Próximo a Vencer';

  @override
  String get otherBorrowedItems => 'Otros Elementos Prestados';

  @override
  String get borrowed => 'Prestado';

  @override
  String get available => 'Disponible';

  @override
  String days(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
      zero: 'hoy',
    );
    return '$_temp0';
  }

  @override
  String overdueBy(String days) {
    return 'Vencido por $days';
  }

  @override
  String dueIn(String days) {
    return 'Vence: $days';
  }

  @override
  String brand(String brand) {
    return 'Marca: $brand';
  }

  @override
  String categoryValue(String category) {
    return 'Categoría: $category';
  }

  @override
  String borrowedBy(String name) {
    return 'Prestado a: $name';
  }

  @override
  String returnBy(String date) {
    return 'Devolver antes de: $date';
  }

  @override
  String toolLentSuccess(String toolName, String borrowerName) {
    return '\"$toolName\" prestado a $borrowerName.';
  }

  @override
  String toolReturnedSuccess(String toolName) {
    return '\"$toolName\" marcado como devuelto.';
  }

  @override
  String errorLoadingTools(String error) {
    return 'Error al cargar herramientas: $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'Error al cargar datos: $error';
  }

  @override
  String errorBorrowingTool(String error) {
    return 'Error al prestar herramienta: $error';
  }

  @override
  String errorReturningTool(String error) {
    return 'Error al devolver herramienta: $error';
  }

  @override
  String get addNewTool => 'Añadir Nueva Herramienta';

  @override
  String get addTool => 'Añadir Herramienta';

  @override
  String get editTool => 'Editar Herramienta';

  @override
  String editToolTitle(String toolName) {
    return 'Editar $toolName';
  }

  @override
  String get deleteTool => 'Eliminar Herramienta';

  @override
  String deleteToolConfirmation(String toolName) {
    return '¿Estás seguro de que deseas eliminar \"$toolName\"? Esto también eliminará su historial de préstamos y la quitará de la comunidad.';
  }

  @override
  String get toolName => 'Nombre de la Herramienta';

  @override
  String get enterToolName => 'Ingresa el nombre de la herramienta';

  @override
  String get pleaseEnterToolName =>
      'Por favor ingresa el nombre de la herramienta';

  @override
  String get brandLabel => 'Marca';

  @override
  String get selectBrandOptional => 'Seleccionar marca (opcional)';

  @override
  String get selectImage => 'Seleccionar Imagen';

  @override
  String get changeImage => 'Cambiar Imagen';

  @override
  String get takePicture => 'Tomar Foto';

  @override
  String get takeNewPicture => 'Tomar Nueva Foto';

  @override
  String toolAddedSuccess(String toolName) {
    return '\"$toolName\" añadida correctamente.';
  }

  @override
  String toolUpdatedSuccess(String toolName) {
    return '\"$toolName\" actualizada correctamente.';
  }

  @override
  String toolDeletedSuccess(String toolName) {
    return '\"$toolName\" eliminada correctamente.';
  }

  @override
  String couldNotSelectImage(String error) {
    return 'No se pudo seleccionar la imagen: $error';
  }

  @override
  String failedToUploadImage(String error) {
    return 'Error al subir la imagen: $error';
  }

  @override
  String failedToAddTool(String error) {
    return 'Error al añadir la herramienta: $error';
  }

  @override
  String failedToUpdateTool(String error) {
    return 'Error al actualizar la herramienta: $error';
  }

  @override
  String failedToDeleteTool(String error) {
    return 'Error al eliminar la herramienta: $error';
  }

  @override
  String get fullName => 'Nombre Completo';

  @override
  String get pleaseEnterFullName => 'Por favor ingresa tu nombre completo';

  @override
  String get saveProfile => 'Guardar Perfil';

  @override
  String get profileUpdatedSuccess => '¡Perfil actualizado correctamente!';

  @override
  String errorUpdatingProfile(String error) {
    return 'Error al actualizar perfil: $error';
  }

  @override
  String emailValue(String email) {
    return 'Correo: $email';
  }

  @override
  String get notAvailable => 'No disponible';

  @override
  String get noEmailAvailable => 'Sin correo disponible';

  @override
  String get noEmailProvided => 'Sin correo proporcionado';

  @override
  String get defaultUser => 'Usuario';

  @override
  String get members => 'Miembros';

  @override
  String get tools => 'Herramientas';

  @override
  String get trustNetwork => 'Red de Confianza';

  @override
  String get recommendations => 'Recomendaciones';

  @override
  String get searchTools => 'Buscar herramientas...';

  @override
  String get sortTools => 'Ordenar herramientas';

  @override
  String get sortByRating => 'Ordenar por Calificación';

  @override
  String get sortByName => 'Ordenar por Nombre';

  @override
  String get sortByBrand => 'Ordenar por Marca';

  @override
  String get noToolsFound => 'No se encontraron herramientas';

  @override
  String get tryAdjustingSearchOrFilters =>
      'Intenta ajustar tu búsqueda o filtros';

  @override
  String get searchMembers => 'Buscar miembros...';

  @override
  String get searchCommunityMembers => 'Buscar miembros de la comunidad...';

  @override
  String get noMembersFound => 'No se encontraron miembros';

  @override
  String get noMembersMatchSearch => 'Ningún miembro coincide con tu búsqueda';

  @override
  String get addTrustedMember => 'Añadir Miembro de Confianza';

  @override
  String get addMember => 'Añadir Miembro';

  @override
  String get editProfile => 'Editar Perfil';

  @override
  String get editMyProfile => 'Editar Mi Perfil';

  @override
  String get name => 'Nombre';

  @override
  String get nameRequired => 'El nombre es obligatorio';

  @override
  String get phone => 'Teléfono';

  @override
  String get address => 'Dirección';

  @override
  String get bio => 'Biografía';

  @override
  String get about => 'Acerca de';

  @override
  String get enterYourName => 'Ingresa tu nombre';

  @override
  String get enterYourEmail => 'Ingresa tu correo';

  @override
  String get enterYourPhone => 'Ingresa tu número de teléfono';

  @override
  String get enterYourAddress => 'Ingresa tu dirección';

  @override
  String get tellUsAboutYourself => 'Cuéntanos sobre ti';

  @override
  String memberAddedToTrust(String memberName) {
    return '$memberName añadido a tu red de confianza';
  }

  @override
  String get memberRemovedFromTrust =>
      'Miembro eliminado de la red de confianza';

  @override
  String get addToTrustNetwork => 'Añadir a la red de confianza';

  @override
  String get removeFromTrustNetwork => 'Quitar de la red de confianza';

  @override
  String errorUpdatingTrust(String error) {
    return 'Error al actualizar confianza: $error';
  }

  @override
  String trustedByCount(int count) {
    return 'Confiado por $count miembros';
  }

  @override
  String trustNetworkSummary(int trustedByCount, int trustsCount) {
    return 'Confiado por $trustedByCount miembros • Confía en $trustsCount miembros';
  }

  @override
  String get availableTools => 'Herramientas Disponibles';

  @override
  String get noToolsAvailableForBorrowing =>
      'No hay herramientas disponibles para préstamo';

  @override
  String get trustedMembersTab => 'Miembros de Confianza';

  @override
  String get trustedByTab => 'Confían en Mí';

  @override
  String get noTrustedMembers => 'Aún no confías en ningún miembro';

  @override
  String get noMembersTrustYou => 'Aún ningún miembro confía en ti';

  @override
  String get noRecommendedToolsYet => 'Aún no hay herramientas recomendadas';

  @override
  String get recommendedToolsHint =>
      'Las herramientas aparecerán aquí a medida que construyas confianza con otros miembros';

  @override
  String ratingsCount(int count) {
    return '($count calificaciones)';
  }

  @override
  String ratingValue(String rating) {
    return 'Calificación: $rating';
  }

  @override
  String get owner => 'Propietario';

  @override
  String get location => 'Ubicación';

  @override
  String get condition => 'Condición';

  @override
  String get lastMaintenance => 'Último Mantenimiento';

  @override
  String get maintenanceNotes => 'Notas de Mantenimiento';

  @override
  String get availableForCommunity => 'Disponible para la Comunidad';

  @override
  String get currentlyBorrowedOut => 'Prestada Actualmente';

  @override
  String get borrowRequestsRequireApproval =>
      'Las solicitudes de préstamo requieren aprobación';

  @override
  String get openForImmediateBorrowing => 'Abierto para préstamo inmediato';

  @override
  String get ratingsAndReviews => 'Calificaciones y Reseñas';

  @override
  String get noRatingsYet => 'Aún no hay calificaciones';

  @override
  String ratedByOn(String raterName, String date) {
    return 'Por $raterName el $date';
  }

  @override
  String get requestToBorrow => 'Solicitar Préstamo';

  @override
  String requestToBorrowTitle(String toolName) {
    return 'Solicitar Préstamo de $toolName';
  }

  @override
  String get notesOptional => 'Notas (Opcional)';

  @override
  String get borrowRequestNotesHint =>
      'Añade información adicional sobre tu solicitud';

  @override
  String get submitRequest => 'Enviar Solicitud';

  @override
  String get borrowRequestSubmitted => 'Solicitud de préstamo enviada';

  @override
  String failedToSubmitBorrowRequest(String error) {
    return 'Error al enviar solicitud: $error';
  }

  @override
  String get communitySharingSettings =>
      'Configuración de Compartir en Comunidad';

  @override
  String get requireApproval => 'Requerir Aprobación';

  @override
  String get requireApprovalDescription =>
      'Aprobar cada solicitud antes de permitir el préstamo';

  @override
  String get allowedBorrowers => 'Prestatarios Permitidos';

  @override
  String get allCommunityMembersCanBorrow =>
      'Todos los miembros de la comunidad pueden pedir prestada esta herramienta';

  @override
  String get addAllowedBorrowers => 'Añadir Prestatarios Permitidos';

  @override
  String get addBorrower => 'Añadir Prestatario';

  @override
  String get makeAvailable => 'Hacer Disponible';

  @override
  String get stopSharing => 'Dejar de Compartir';

  @override
  String get toolAvailableForCommunity =>
      'La herramienta ahora está disponible para compartir en la comunidad';

  @override
  String get failedToUpdateSettings =>
      'Error al actualizar la configuración de compartir';

  @override
  String get noPermissionToUpdate =>
      'No tienes permiso para actualizar esta herramienta';

  @override
  String get toolNotFound => 'Herramienta no encontrada en la base de datos';

  @override
  String get networkError => 'Error de red. Verifica tu conexión';

  @override
  String get removeFromCommunity => 'Quitar de la Comunidad';

  @override
  String get removeFromCommunityConfirmation =>
      '¿Estás seguro de quitar esta herramienta del uso compartido? Otros miembros ya no podrán pedirla prestada.';

  @override
  String get toolRemovedFromSharing =>
      'Herramienta eliminada del compartir en comunidad';

  @override
  String get failedToRemoveFromCommunity =>
      'Error al quitar la herramienta de la comunidad';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeSystem => 'Predeterminado del sistema';

  @override
  String get themeLight => 'Modo claro';

  @override
  String get themeDark => 'Modo oscuro';

  @override
  String get personalizedAds => 'Anuncios personalizados';

  @override
  String get personalizedAdsSubtitle =>
      'Permitir anuncios personalizados en móvil (desactivar para anuncios no personalizados)';

  @override
  String get appVersion => 'Versión de la app';

  @override
  String get dangerZone => 'Cuenta y privacidad';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountSubtitle =>
      'Eliminar permanentemente tu cuenta, herramientas y perfil comunitario';

  @override
  String get deleteAccountConfirmTitle => '¿Eliminar cuenta permanentemente?';

  @override
  String get deleteAccountConfirmBody =>
      'Esto eliminará permanentemente todas tus herramientas, historial de préstamos y datos de perfil. Esta acción no se puede deshacer.';

  @override
  String get deleteAccountRequiresRecentLogin =>
      'Por seguridad, cierra sesión, vuelve a iniciar sesión e intenta eliminar tu cuenta de nuevo.';

  @override
  String get accountDeletedSuccess => 'Tu cuenta ha sido eliminada.';

  @override
  String errorDeletingAccount(String error) {
    return 'No se pudo eliminar la cuenta: $error';
  }

  @override
  String get totalToolsCount => 'Total';

  @override
  String get borrowedCountLabel => 'Prestadas';

  @override
  String get dueSoonCountLabel => 'Por vencer';

  @override
  String get overdueCountLabel => 'Vencidas';

  @override
  String get allToolsInShedTitle =>
      '¡Todas las herramientas están en el cobertizo!';

  @override
  String get allToolsInShedSubtitle =>
      'Cuando prestes una herramienta, aquí aparecerán las fechas de vencimiento y accesos rápidos de contacto.';

  @override
  String get callBorrower => 'Llamar al prestatario';

  @override
  String get smsBorrower => 'Enviar SMS';

  @override
  String get emailBorrower => 'Enviar correo';

  @override
  String overdueBannerMessage(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count herramientas prestadas requieren atención (vencidas o vencen en 3 días).',
      one:
          '1 herramienta prestada requiere atención (vencida o vence en 3 días).',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'Todas';

  @override
  String get filterShared => 'Compartidas';

  @override
  String get categoryLabel => 'Categoría';

  @override
  String get selectCategoryOptional => 'Seleccionar categoría (opcional)';

  @override
  String get catPowerTools => 'Herramientas eléctricas';

  @override
  String get catHandTools => 'Herramientas manuales';

  @override
  String get catGarden => 'Jardín y exterior';

  @override
  String get catMeasuring => 'Medición';

  @override
  String get catPainting => 'Pintura y acabado';

  @override
  String get catAutomotive => 'Automotriz';

  @override
  String get catLadders => 'Escaleras';

  @override
  String get catOther => 'Otro';

  @override
  String get condNew => 'Nueva';

  @override
  String get condExcellent => 'Excelente';

  @override
  String get condGood => 'Buena';

  @override
  String get condFair => 'Usada';

  @override
  String get condNeedsService => 'Requiere mantenimiento';

  @override
  String get customBrandLabel => 'Marca personalizada';

  @override
  String get locationHint => 'p. ej. Garaje, Estante B2';

  @override
  String get notesLabel => 'Notas';

  @override
  String get selectMaintenanceDate => 'Cambiar fecha';

  @override
  String get borrowHistoryTitle => 'Historial de Préstamos';

  @override
  String get noBorrowHistoryYet =>
      'Aún no hay historial de préstamos registrado.';

  @override
  String borrowedPeriod(String borrowDate, String returnDate) {
    return 'Prestado: $borrowDate • Devuelto: $returnDate';
  }

  @override
  String get rateTool => 'Calificar Herramienta';

  @override
  String rateToolTitle(String toolName) {
    return 'Calificar $toolName';
  }

  @override
  String get yourRating => 'Tu Calificación';

  @override
  String get reviewCommentOptional => 'Comentario (opcional)';

  @override
  String get returnedOnTime => 'Devuelto a tiempo';

  @override
  String get inGoodCondition => 'Herramienta en buen estado';

  @override
  String get submitRating => 'Enviar Calificación';

  @override
  String get ratingSubmittedSuccess =>
      '¡Gracias! Tu calificación fue guardada.';

  @override
  String errorSubmittingRating(String error) {
    return 'No se pudo enviar la calificación: $error';
  }

  @override
  String get requestsTab => 'Solicitudes';

  @override
  String get incomingRequests => 'Recibidas';

  @override
  String get outgoingRequests => 'Enviadas';

  @override
  String get noIncomingRequests => 'No hay solicitudes de préstamo recibidas.';

  @override
  String get noOutgoingRequests =>
      'Aún no has enviado solicitudes de préstamo.';

  @override
  String requestedBy(String name) {
    return 'Solicitado por: $name';
  }

  @override
  String requestDates(String startDate, String endDate) {
    return '$startDate – $endDate';
  }

  @override
  String get approve => 'Aprobar';

  @override
  String get decline => 'Rechazar';

  @override
  String get statusPending => 'Pendiente';

  @override
  String get statusApproved => 'Aprobada';

  @override
  String get statusDeclined => 'Rechazada';

  @override
  String get requestApprovedSuccess =>
      '¡Solicitud aprobada y herramienta marcada como prestada!';

  @override
  String get requestDeclinedSuccess => 'Solicitud rechazada.';
}
