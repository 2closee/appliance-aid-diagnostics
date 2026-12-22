DROP POLICY IF EXISTS "Users can create own reports" ON public.diagnostic_reports;
DROP POLICY IF EXISTS "Users can view own reports" ON public.diagnostic_reports;
CREATE POLICY "Users can create own reports" ON public.diagnostic_reports
  FOR INSERT TO authenticated
  WITH CHECK (
    auth.uid() = user_id
    AND EXISTS (
      SELECT 1 FROM public.diagnostic_conversations dc
      WHERE dc.id = diagnostic_reports.conversation_id
        AND dc.user_id = auth.uid()
    )
  );
CREATE POLICY "Users can view own reports" ON public.diagnostic_reports
  FOR SELECT TO authenticated
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "System can insert notifications" ON public.notifications;
DROP POLICY IF EXISTS "System can insert delivery history" ON public.delivery_status_history;
DROP POLICY IF EXISTS "System can insert notifications" ON public.completion_feedback_notifications;
DROP POLICY IF EXISTS "System can create warranties" ON public.repair_warranties;
DROP POLICY IF EXISTS "System can insert cleanup logs" ON public.cleanup_logs;

DROP POLICY IF EXISTS "Authenticated view pricing" ON public.overpass_pricing;
CREATE POLICY "Riders can view active pricing" ON public.overpass_pricing
  FOR SELECT TO authenticated
  USING (active IS TRUE AND public.get_rider_id(auth.uid()) IS NOT NULL);

DROP POLICY IF EXISTS "Anyone can read reviews" ON public.repair_center_reviews;
CREATE POLICY "Anyone can read verified reviews" ON public.repair_center_reviews
  FOR SELECT TO authenticated
  USING (is_verified IS TRUE);

DROP POLICY IF EXISTS "Anyone signed in can read active tiers" ON public.protection_pricing_tiers;
CREATE POLICY "Anyone signed in can read active tiers" ON public.protection_pricing_tiers
  FOR SELECT TO authenticated
  USING (is_active IS TRUE);

DROP POLICY IF EXISTS "Public can submit registration" ON public.student_registrations;
DROP POLICY IF EXISTS "Public role can submit registration" ON public.student_registrations;
CREATE POLICY "Public can submit pending registrations" ON public.student_registrations
  FOR INSERT TO anon, authenticated
  WITH CHECK (
    status = 'pending'
    AND payment_status = 'unpaid'
    AND account_created IS FALSE
    AND reviewed_by IS NULL
    AND reviewed_at IS NULL
    AND batch_id IS NULL
    AND projected_batch_number IS NULL
    AND matriculation_number IS NULL
    AND (user_id IS NULL OR user_id = auth.uid())
  );

DROP POLICY IF EXISTS "Anyone can view batches" ON public.course_batches;
CREATE POLICY "Anyone can view open batches" ON public.course_batches
  FOR SELECT TO anon, authenticated
  USING (status = 'open');

DROP POLICY IF EXISTS "Anyone can view location_programs" ON public.location_programs;
CREATE POLICY "Anyone can view active location programs" ON public.location_programs
  FOR SELECT TO anon, authenticated
  USING (is_active IS TRUE);

DROP POLICY IF EXISTS "Anyone can create recommendations" ON public.repair_center_recommendations;
CREATE POLICY "Anyone can submit pending recommendations" ON public.repair_center_recommendations
  FOR INSERT TO anon, authenticated
  WITH CHECK (
    status = 'pending'
    AND reviewed_at IS NULL
    AND reviewed_by IS NULL
    AND (recommended_by_user_id IS NULL OR recommended_by_user_id = auth.uid())
  );

DROP POLICY IF EXISTS "Anyone can view certification courses" ON public.certification_courses;
CREATE POLICY "Anyone can view active certification courses" ON public.certification_courses
  FOR SELECT TO anon, authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.certifications c
      WHERE c.id = certification_courses.certification_id
        AND c.is_active IS TRUE
    )
  );

DROP POLICY IF EXISTS "Anyone can view certifications" ON public.certifications;
CREATE POLICY "Anyone can view active certifications" ON public.certifications
  FOR SELECT TO anon, authenticated
  USING (is_active IS TRUE);

DROP POLICY IF EXISTS "Anyone authenticated can view sessions" ON public.training_sessions;
CREATE POLICY "Authenticated users can view scheduled sessions" ON public.training_sessions
  FOR SELECT TO authenticated
  USING (is_cancelled IS NOT TRUE);

DROP POLICY IF EXISTS "Anyone can view diagnostic attachments" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can upload diagnostic attachments" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can update diagnostic attachments" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can delete diagnostic attachments" ON storage.objects;
CREATE POLICY "Owners can view diagnostic attachments" ON storage.objects
  FOR SELECT TO authenticated
  USING (bucket_id = 'diagnostic-attachments' AND owner_id = (SELECT auth.uid()::text));
CREATE POLICY "Owners can upload diagnostic attachments" ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'diagnostic-attachments' AND owner_id = (SELECT auth.uid()::text));
CREATE POLICY "Owners can update diagnostic attachments" ON storage.objects
  FOR UPDATE TO authenticated
  USING (bucket_id = 'diagnostic-attachments' AND owner_id = (SELECT auth.uid()::text))
  WITH CHECK (bucket_id = 'diagnostic-attachments' AND owner_id = (SELECT auth.uid()::text));
CREATE POLICY "Owners can delete diagnostic attachments" ON storage.objects
  FOR DELETE TO authenticated
  USING (bucket_id = 'diagnostic-attachments' AND owner_id = (SELECT auth.uid()::text));