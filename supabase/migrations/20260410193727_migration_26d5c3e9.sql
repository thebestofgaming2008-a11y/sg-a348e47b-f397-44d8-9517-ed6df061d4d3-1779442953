-- ============================================================================
-- STEP 3: RLS POLICIES (Secure access control)
-- ============================================================================

-- Enable RLS on all tables
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.coupons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wishlists ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.site_sections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shipping_zones ENABLE ROW LEVEL SECURITY;

-- PRODUCTS: Public read, admin write
CREATE POLICY "public_read_products" ON public.products FOR SELECT USING (true);
CREATE POLICY "admin_manage_products" ON public.products FOR ALL USING (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin')
);

-- CATEGORIES: Public read, admin write
CREATE POLICY "public_read_categories" ON public.categories FOR SELECT USING (true);
CREATE POLICY "admin_manage_categories" ON public.categories FOR ALL USING (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin')
);

-- ORDERS: Users see own orders, admin sees all
CREATE POLICY "users_read_own_orders" ON public.orders FOR SELECT USING (
  auth.uid() = user_id OR 
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin')
);
CREATE POLICY "users_create_orders" ON public.orders FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "admin_manage_orders" ON public.orders FOR ALL USING (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin')
);

-- ORDER ITEMS: Follow order visibility
CREATE POLICY "read_order_items" ON public.order_items FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM public.orders 
    WHERE orders.id = order_items.order_id 
    AND (orders.user_id = auth.uid() OR EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin'))
  )
);
CREATE POLICY "create_order_items" ON public.order_items FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM public.orders WHERE orders.id = order_items.order_id AND orders.user_id = auth.uid())
);
CREATE POLICY "admin_manage_order_items" ON public.order_items FOR ALL USING (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin')
);

-- COUPONS: Public read active, admin manage all
CREATE POLICY "public_read_coupons" ON public.coupons FOR SELECT USING (active = true);
CREATE POLICY "admin_manage_coupons" ON public.coupons FOR ALL USING (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin')
);

-- REVIEWS: Public read approved, users write own, admin manage
CREATE POLICY "public_read_reviews" ON public.reviews FOR SELECT USING (approved = true);
CREATE POLICY "users_create_reviews" ON public.reviews FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "users_update_own_reviews" ON public.reviews FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "admin_manage_reviews" ON public.reviews FOR ALL USING (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin')
);

-- WISHLISTS: Users manage their own
CREATE POLICY "users_manage_wishlist" ON public.wishlists FOR ALL USING (auth.uid() = user_id);

-- SITE SECTIONS: Public read, admin write
CREATE POLICY "public_read_sections" ON public.site_sections FOR SELECT USING (true);
CREATE POLICY "admin_manage_sections" ON public.site_sections FOR ALL USING (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin')
);

-- SHIPPING ZONES: Public read active, admin manage
CREATE POLICY "public_read_shipping" ON public.shipping_zones FOR SELECT USING (is_active = true);
CREATE POLICY "admin_manage_shipping" ON public.shipping_zones FOR ALL USING (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin')
);

-- USER ROLES: Admin only
CREATE POLICY "admin_manage_roles" ON public.user_roles FOR ALL USING (
  EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = auth.uid() AND role = 'admin')
);

-- ============================================================================
-- STEP 4: INDEXES (Performance optimization)
-- ============================================================================

CREATE INDEX idx_products_category ON public.products(category);
CREATE INDEX idx_products_slug ON public.products(slug);
CREATE INDEX idx_products_featured ON public.products(is_featured) WHERE is_featured = true;
CREATE INDEX idx_products_tags ON public.products USING GIN(tags);
CREATE INDEX idx_orders_user ON public.orders(user_id);
CREATE INDEX idx_orders_status ON public.orders(status);
CREATE INDEX idx_order_items_order ON public.order_items(order_id);
CREATE INDEX idx_reviews_product ON public.reviews(product_id);
CREATE INDEX idx_wishlists_user ON public.wishlists(user_id);