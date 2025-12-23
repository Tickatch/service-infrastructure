-- =============================================================================
-- Tickatch Database Initialization Script
-- =============================================================================

-- =============================================================================
-- 0. Extensions (public 스키마에 생성)
-- =============================================================================
CREATE EXTENSION IF NOT EXISTS vector;

-- =============================================================================
-- 1. Auth Service Schema
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS auth_service;
SET search_path TO auth_service, public;

CREATE TABLE IF NOT EXISTS auths (
                                     id                      UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    email                   VARCHAR(255)    NOT NULL,
    user_type               VARCHAR(20)     NOT NULL,
    password                VARCHAR(500),
    status                  VARCHAR(20)     NOT NULL DEFAULT 'ACTIVE',
    login_fail_count        INTEGER         NOT NULL DEFAULT 0,
    last_login_at           TIMESTAMP,
    created_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              VARCHAR(100),
    updated_at              TIMESTAMP,
    updated_by              VARCHAR(100),
    deleted_at              TIMESTAMP,
    deleted_by              VARCHAR(100),
    CONSTRAINT uk_auth_email_user_type UNIQUE (email, user_type),
    CONSTRAINT chk_user_type CHECK (user_type IN ('CUSTOMER', 'SELLER', 'ADMIN')),
    CONSTRAINT chk_auth_status CHECK (status IN ('ACTIVE', 'LOCKED', 'WITHDRAWN')),
    CONSTRAINT chk_login_fail_count CHECK (login_fail_count >= 0)
    );

CREATE INDEX IF NOT EXISTS idx_auth_email ON auths(email);
CREATE INDEX IF NOT EXISTS idx_auth_user_type ON auths(user_type);
CREATE INDEX IF NOT EXISTS idx_auth_status ON auths(status);
CREATE INDEX IF NOT EXISTS idx_auth_deleted_at ON auths(deleted_at);

CREATE TABLE IF NOT EXISTS auth_providers (
                                              id                      UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_id                 UUID            NOT NULL,
    provider                VARCHAR(20)     NOT NULL,
    provider_user_id        VARCHAR(255)    NOT NULL,
    connected_at            TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_auth_provider_auth FOREIGN KEY (auth_id) REFERENCES auths(id) ON DELETE CASCADE,
    CONSTRAINT uk_auth_provider UNIQUE (auth_id, provider),
    CONSTRAINT chk_provider_type CHECK (provider IN ('KAKAO', 'NAVER', 'GOOGLE'))
    );

CREATE INDEX IF NOT EXISTS idx_auth_provider_auth_id ON auth_providers(auth_id);
CREATE INDEX IF NOT EXISTS idx_auth_provider_provider ON auth_providers(provider);
CREATE INDEX IF NOT EXISTS idx_auth_provider_provider_user_id ON auth_providers(provider_user_id);

CREATE TABLE IF NOT EXISTS refresh_tokens (
                                              id                      UUID            PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_id                 UUID            NOT NULL,
    token                   VARCHAR(500)    NOT NULL,
    device_info             VARCHAR(500),
    expires_at              TIMESTAMP       NOT NULL,
    created_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    revoked                 BOOLEAN         NOT NULL DEFAULT FALSE,
    remember_me             BOOLEAN         NOT NULL DEFAULT FALSE,
    CONSTRAINT uk_refresh_token UNIQUE (token)
    );

CREATE INDEX IF NOT EXISTS idx_refresh_token_auth_id ON refresh_tokens(auth_id);
CREATE INDEX IF NOT EXISTS idx_refresh_token_token ON refresh_tokens(token);
CREATE INDEX IF NOT EXISTS idx_refresh_token_expires_at ON refresh_tokens(expires_at);
CREATE INDEX IF NOT EXISTS idx_refresh_token_revoked ON refresh_tokens(revoked);

-- =============================================================================
-- 2. User Service Schema
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS user_service;
SET search_path TO user_service, public;

CREATE TABLE IF NOT EXISTS customers (
                                         id                      UUID            PRIMARY KEY,
                                         email                   VARCHAR(255)    NOT NULL,
    name                    VARCHAR(50)     NOT NULL,
    phone                   VARCHAR(20),
    status                  VARCHAR(20)     NOT NULL DEFAULT 'ACTIVE',
    grade                   VARCHAR(20)     NOT NULL DEFAULT 'NORMAL',
    birth_date              DATE,
    created_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              VARCHAR(100),
    updated_at              TIMESTAMP,
    updated_by              VARCHAR(100),
    deleted_at              TIMESTAMP,
    deleted_by              VARCHAR(100),
    CONSTRAINT chk_customer_status CHECK (status IN ('ACTIVE', 'SUSPENDED', 'WITHDRAWN')),
    CONSTRAINT chk_customer_grade CHECK (grade IN ('NORMAL', 'VIP'))
    );

CREATE INDEX IF NOT EXISTS idx_customer_email ON customers(email);
CREATE INDEX IF NOT EXISTS idx_customer_status ON customers(status);
CREATE INDEX IF NOT EXISTS idx_customer_grade ON customers(grade);
CREATE INDEX IF NOT EXISTS idx_customer_deleted_at ON customers(deleted_at);

CREATE TABLE IF NOT EXISTS sellers (
                                       id                      UUID            PRIMARY KEY,
                                       email                   VARCHAR(255)    NOT NULL,
    name                    VARCHAR(50)     NOT NULL,
    phone                   VARCHAR(20),
    status                  VARCHAR(20)     NOT NULL DEFAULT 'ACTIVE',
    business_name           VARCHAR(200)    NOT NULL,
    business_number         VARCHAR(20)     NOT NULL,
    representative_name     VARCHAR(100)    NOT NULL,
    business_zip_code       VARCHAR(10),
    business_address1       VARCHAR(200),
    business_address2       VARCHAR(200),
    bank_code               VARCHAR(10),
    account_number          VARCHAR(50),
    account_holder          VARCHAR(100),
    seller_status           VARCHAR(20)     NOT NULL DEFAULT 'PENDING',
    approved_at             TIMESTAMP,
    approved_by             VARCHAR(100),
    rejected_reason         VARCHAR(500),
    created_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              VARCHAR(100),
    updated_at              TIMESTAMP,
    updated_by              VARCHAR(100),
    deleted_at              TIMESTAMP,
    deleted_by              VARCHAR(100),
    CONSTRAINT chk_seller_status CHECK (status IN ('ACTIVE', 'SUSPENDED', 'WITHDRAWN')),
    CONSTRAINT chk_seller_seller_status CHECK (seller_status IN ('PENDING', 'APPROVED', 'REJECTED'))
    );

CREATE INDEX IF NOT EXISTS idx_seller_email ON sellers(email);
CREATE INDEX IF NOT EXISTS idx_seller_status ON sellers(status);
CREATE INDEX IF NOT EXISTS idx_seller_seller_status ON sellers(seller_status);
CREATE INDEX IF NOT EXISTS idx_seller_business_number ON sellers(business_number);
CREATE INDEX IF NOT EXISTS idx_seller_deleted_at ON sellers(deleted_at);

CREATE TABLE IF NOT EXISTS admins (
                                      id                      UUID            PRIMARY KEY,
                                      email                   VARCHAR(255)    NOT NULL,
    name                    VARCHAR(50)     NOT NULL,
    phone                   VARCHAR(20),
    department              VARCHAR(100),
    status                  VARCHAR(20)     NOT NULL DEFAULT 'ACTIVE',
    admin_role              VARCHAR(20)     NOT NULL DEFAULT 'MANAGER',
    created_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              VARCHAR(100),
    updated_at              TIMESTAMP,
    updated_by              VARCHAR(100),
    deleted_at              TIMESTAMP,
    deleted_by              VARCHAR(100),
    CONSTRAINT chk_admin_status CHECK (status IN ('ACTIVE', 'SUSPENDED', 'WITHDRAWN')),
    CONSTRAINT chk_admin_role CHECK (admin_role IN ('MANAGER', 'ADMIN'))
    );

CREATE INDEX IF NOT EXISTS idx_admin_email ON admins(email);
CREATE INDEX IF NOT EXISTS idx_admin_status ON admins(status);
CREATE INDEX IF NOT EXISTS idx_admin_role ON admins(admin_role);
CREATE INDEX IF NOT EXISTS idx_admin_deleted_at ON admins(deleted_at);

-- =============================================================================
-- 3. File Service Schema
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS file_service;

-- =============================================================================
-- 4. Product Service Schema
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS product_service;
SET search_path TO product_service, public;

CREATE TABLE IF NOT EXISTS p_product (
                                         id                      BIGSERIAL       PRIMARY KEY,
                                         seller_id               VARCHAR(50)     NOT NULL,
    name                    VARCHAR(50)     NOT NULL,
    product_type            VARCHAR(20)     NOT NULL,
    running_time            INTEGER         NOT NULL,
    product_status          VARCHAR(20)     NOT NULL DEFAULT 'DRAFT',
    rejection_reason        VARCHAR(500),
    start_at                TIMESTAMP       NOT NULL,
    end_at                  TIMESTAMP       NOT NULL,
    sale_start_at           TIMESTAMP,
    sale_end_at             TIMESTAMP,
    stage_id                BIGINT          NOT NULL,
    stage_name              VARCHAR(255)    NOT NULL,
    arthall_id              BIGINT          NOT NULL,
    arthall_name            VARCHAR(255)    NOT NULL,
    arthall_address         VARCHAR(500)    NOT NULL,
    total_seats             INTEGER         DEFAULT 0,
    available_seats         INTEGER         DEFAULT 0,
    seat_updated_at         TIMESTAMP,
    view_count              BIGINT          DEFAULT 0,
    reservation_count       INTEGER         DEFAULT 0,
    description             VARCHAR(5000),
    poster_image_url        VARCHAR(500),
    detail_image_urls       JSON,
    cast_info               VARCHAR(1000),
    notice                  VARCHAR(2000),
    organizer               VARCHAR(100),
    agency                  VARCHAR(100),
    age_rating              VARCHAR(20)     DEFAULT 'ALL',
    restriction_notice      VARCHAR(500),
    max_tickets_per_person  INTEGER         DEFAULT 1,
    id_verification_required BOOLEAN        DEFAULT FALSE,
    transferable            BOOLEAN         DEFAULT FALSE,
    admission_minutes_before INTEGER        DEFAULT 30,
    late_entry_allowed      BOOLEAN         DEFAULT FALSE,
    late_entry_notice       VARCHAR(200),
    has_intermission        BOOLEAN         DEFAULT FALSE,
    intermission_minutes    INTEGER,
    photography_allowed     BOOLEAN         DEFAULT FALSE,
    food_allowed            BOOLEAN         DEFAULT FALSE,
    cancellable             BOOLEAN         DEFAULT TRUE,
    cancel_deadline_days    INTEGER         DEFAULT 1,
    refund_policy_text      VARCHAR(1000),
    created_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              VARCHAR(100),
    updated_at              TIMESTAMP,
    updated_by              VARCHAR(100),
    deleted_at              TIMESTAMP,
    deleted_by              VARCHAR(100),
    CONSTRAINT chk_product_type CHECK (product_type IN ('CONCERT', 'MUSICAL', 'PLAY', 'SPORTS')),
    CONSTRAINT chk_product_status CHECK (product_status IN ('DRAFT', 'PENDING', 'APPROVED', 'REJECTED', 'SCHEDULED', 'ON_SALE', 'CLOSED', 'COMPLETED', 'CANCELLED')),
    CONSTRAINT chk_age_rating CHECK (age_rating IN ('ALL', 'TWELVE', 'FIFTEEN', 'NINETEEN')),
    CONSTRAINT chk_schedule CHECK (end_at > start_at),
    CONSTRAINT chk_running_time CHECK (running_time > 0)
    );

CREATE INDEX IF NOT EXISTS idx_product_seller_id ON p_product(seller_id);
CREATE INDEX IF NOT EXISTS idx_product_status ON p_product(product_status);
CREATE INDEX IF NOT EXISTS idx_product_stage_id ON p_product(stage_id);
CREATE INDEX IF NOT EXISTS idx_product_product_type ON p_product(product_type);
CREATE INDEX IF NOT EXISTS idx_product_deleted_at ON p_product(deleted_at);
CREATE INDEX IF NOT EXISTS idx_product_start_at ON p_product(start_at);
CREATE INDEX IF NOT EXISTS idx_product_sale_start_at ON p_product(sale_start_at);

CREATE TABLE IF NOT EXISTS p_product_seat_grade (
                                                    id                      BIGSERIAL       PRIMARY KEY,
                                                    product_id              BIGINT          NOT NULL,
                                                    grade_name              VARCHAR(20)     NOT NULL,
    price                   BIGINT          NOT NULL,
    total_seats             INTEGER         NOT NULL,
    available_seats         INTEGER         NOT NULL,
    display_order           INTEGER,
    created_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP,
    CONSTRAINT fk_seat_grade_product FOREIGN KEY (product_id) REFERENCES p_product(id) ON DELETE CASCADE,
    CONSTRAINT chk_seat_grade_price CHECK (price >= 0),
    CONSTRAINT chk_seat_grade_total_seats CHECK (total_seats > 0),
    CONSTRAINT chk_seat_grade_available_seats CHECK (available_seats >= 0 AND available_seats <= total_seats)
    );

CREATE INDEX IF NOT EXISTS idx_seat_grade_product_id ON p_product_seat_grade(product_id);
CREATE INDEX IF NOT EXISTS idx_seat_grade_grade_name ON p_product_seat_grade(grade_name);

COMMENT ON TABLE p_product IS '상품 테이블';
COMMENT ON TABLE p_product_seat_grade IS '좌석 등급 테이블';

-- =============================================================================
-- 5. Reservation Seat Service Schema
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS reservation_seat;
SET search_path TO reservation_seat, public;

CREATE TABLE IF NOT EXISTS p_reservation_seat (
                                                  id                      BIGSERIAL       PRIMARY KEY,
                                                  product_id              BIGINT          NOT NULL,
                                                  seat_number             VARCHAR(255)    NOT NULL,
    grade                   VARCHAR(255)    NOT NULL,
    price                   BIGINT          NOT NULL,
    status                  VARCHAR(50)     NOT NULL,
    reserver_id             UUID,
    created_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_reservation_seat_status CHECK (status IN ('AVAILABLE', 'PREEMPT', 'RESERVED')),
    CONSTRAINT chk_reservation_seat_price CHECK (price >= 0)
    );

CREATE INDEX IF NOT EXISTS idx_reservation_seat_product_id ON p_reservation_seat(product_id);
CREATE INDEX IF NOT EXISTS idx_reservation_seat_status ON p_reservation_seat(status);
CREATE INDEX IF NOT EXISTS idx_reservation_seat_reserver_id ON p_reservation_seat(reserver_id);
CREATE INDEX IF NOT EXISTS idx_reservation_seat_product_status ON p_reservation_seat(product_id, status);

COMMENT ON TABLE p_reservation_seat IS '예매 좌석 테이블';

-- =============================================================================
-- 6. Arthall Service Schema (with pgvector)
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS arthall_service;
SET search_path TO arthall_service, public;

CREATE TABLE IF NOT EXISTS p_arthall (
                                         id                      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                         name                    VARCHAR(50)     NOT NULL,
    address                 VARCHAR(255)    NOT NULL,
    status                  VARCHAR(20)     NOT NULL,
    created_at              TIMESTAMP       NOT NULL DEFAULT NOW(),
    created_by              VARCHAR(100)    NOT NULL,
    updated_at              TIMESTAMP       NOT NULL DEFAULT NOW(),
    updated_by              VARCHAR(100)    NOT NULL,
    deleted_at              TIMESTAMP,
    deleted_by              VARCHAR(100)
    );

CREATE INDEX IF NOT EXISTS idx_arthall_status ON p_arthall(status);
CREATE INDEX IF NOT EXISTS idx_arthall_name ON p_arthall(name);
CREATE INDEX IF NOT EXISTS idx_arthall_deleted_at ON p_arthall(deleted_at);

COMMENT ON TABLE p_arthall IS '공연장 테이블';

CREATE TABLE IF NOT EXISTS p_stage (
                                       id                      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                       arthall_id              BIGINT          NOT NULL REFERENCES p_arthall(id),
    name                    VARCHAR(50)     NOT NULL,
    status                  VARCHAR(20)     NOT NULL,
    created_at              TIMESTAMP       NOT NULL DEFAULT NOW(),
    created_by              VARCHAR(100)    NOT NULL,
    updated_at              TIMESTAMP       NOT NULL DEFAULT NOW(),
    updated_by              VARCHAR(100)    NOT NULL,
    deleted_at              TIMESTAMP,
    deleted_by              VARCHAR(100)
    );

CREATE INDEX IF NOT EXISTS idx_stage_arthall_id ON p_stage(arthall_id);
CREATE INDEX IF NOT EXISTS idx_stage_status ON p_stage(status);
CREATE INDEX IF NOT EXISTS idx_stage_deleted_at ON p_stage(deleted_at);

COMMENT ON TABLE p_stage IS '무대 테이블';

CREATE TABLE IF NOT EXISTS p_stageseat (
                                           id                      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                           stage_id                BIGINT          NOT NULL REFERENCES p_stage(id),
    seatNumber              VARCHAR(10)     NOT NULL,
    status                  VARCHAR(20)     NOT NULL CHECK (status IN ('ACTIVE', 'INACTIVE')),
    row                     INT             NOT NULL,
    col                     INT             NOT NULL,
    vector                  VECTOR(2)       NOT NULL,
    created_at              TIMESTAMP       NOT NULL DEFAULT NOW(),
    created_by              VARCHAR(100)    NOT NULL,
    updated_at              TIMESTAMP       NOT NULL DEFAULT NOW(),
    updated_by              VARCHAR(100)    NOT NULL,
    deleted_at              TIMESTAMP,
    deleted_by              VARCHAR(100)
    );

CREATE INDEX IF NOT EXISTS idx_stageseat_stage_id ON p_stageseat(stage_id);
CREATE INDEX IF NOT EXISTS idx_stageseat_status ON p_stageseat(status);

COMMENT ON TABLE p_stageseat IS '무대 좌석 테이블';
COMMENT ON COLUMN p_stageseat.vector IS '좌석 위치 벡터 (2D)';

-- =============================================================================
-- 7. Reservation Service Schema
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS reservation_service;
SET search_path TO reservation_service, public;

CREATE TABLE IF NOT EXISTS p_reservation (
                                             id                      UUID            NOT NULL PRIMARY KEY,
                                             created_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              VARCHAR(255)    NOT NULL,
    deleted_at              TIMESTAMP(6),
    deleted_by              VARCHAR(255),
    updated_by              VARCHAR(255)    NOT NULL,
    price                   BIGINT,
    product_id              BIGINT,
    product_name            VARCHAR(65)     NOT NULL,
    seat_id                 BIGINT,
    seat_number             VARCHAR(30)     NOT NULL,
    reservation_number      VARCHAR(255)    NOT NULL,
    reserver_id             UUID,
    reserver_name           VARCHAR(45),
    status                  VARCHAR(255)    NOT NULL,
    expire_at               TIMESTAMP(6),
    CONSTRAINT uk_reservation_number UNIQUE (reservation_number),
    CONSTRAINT chk_reservation_status CHECK (status IN ('INIT', 'PENDING_PAYMENT', 'CONFIRMED', 'PAYMENT_FAILED', 'CANCELED', 'EXPIRED'))
    );

CREATE INDEX IF NOT EXISTS idx_reservation_reserver_id ON p_reservation(reserver_id);
CREATE INDEX IF NOT EXISTS idx_reservation_number ON p_reservation(reservation_number);
CREATE INDEX IF NOT EXISTS idx_reservation_status ON p_reservation(status);
CREATE INDEX IF NOT EXISTS idx_reservation_expire_at ON p_reservation(expire_at);
CREATE INDEX IF NOT EXISTS idx_reservation_product_id ON p_reservation(product_id);
CREATE INDEX IF NOT EXISTS idx_reservation_deleted_at ON p_reservation(deleted_at);

COMMENT ON TABLE p_reservation IS '예매 정보';

-- =============================================================================
-- 8. Payment Service Schema
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS payment_service;
SET search_path TO payment_service, public;

CREATE TABLE IF NOT EXISTS p_payment (
                                         id                      UUID            NOT NULL PRIMARY KEY,
                                         created_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              VARCHAR(255)    NOT NULL,
    deleted_at              TIMESTAMP(6),
    deleted_by              VARCHAR(255),
    updated_by              VARCHAR(255)    NOT NULL,
    approved_at             TIMESTAMP(6),
    refund_reason           VARCHAR(255),
    canceled_at             TIMESTAMP(6),
    method                  VARCHAR(255)    NOT NULL,
    order_id                UUID            NOT NULL,
    order_name              VARCHAR(255)    NOT NULL,
    refunded_at             TIMESTAMP(6),
    retry_count             INTEGER         DEFAULT 0,
    status                  VARCHAR(255)    NOT NULL,
    total_price             BIGINT          NOT NULL,
    CONSTRAINT uk_payment_order_id UNIQUE (order_id),
    CONSTRAINT chk_payment_refund_reason CHECK (refund_reason IN ('CUSTOMER_CANCEL', 'PRODUCT_CANCEL')),
    CONSTRAINT chk_payment_method CHECK (method = 'TOSS_CARD'),
    CONSTRAINT chk_payment_status CHECK (status IN ('REQUESTED', 'SUCCESS', 'CANCEL', 'FAIL', 'REFUND', 'REFUND_FAIL', 'EXPIRED', 'PROCESSING'))
    );

CREATE INDEX IF NOT EXISTS idx_payment_status ON p_payment(status);
CREATE INDEX IF NOT EXISTS idx_payment_order_id ON p_payment(order_id);
CREATE INDEX IF NOT EXISTS idx_payment_created_at ON p_payment(created_at);
CREATE INDEX IF NOT EXISTS idx_payment_deleted_at ON p_payment(deleted_at);

COMMENT ON TABLE p_payment IS '결제 정보';

CREATE TABLE IF NOT EXISTS p_payment_detail (
                                                id                      UUID            NOT NULL PRIMARY KEY,
                                                payment_type            VARCHAR(31)     NOT NULL,
    payment_id              UUID            NOT NULL REFERENCES p_payment(id) ON DELETE CASCADE,
    payment_key             VARCHAR(255)    NOT NULL
    );

CREATE INDEX IF NOT EXISTS idx_payment_detail_payment_id ON p_payment_detail(payment_id);
CREATE INDEX IF NOT EXISTS idx_payment_detail_type ON p_payment_detail(payment_type);

COMMENT ON TABLE p_payment_detail IS '결제 상세 정보';

CREATE TABLE IF NOT EXISTS p_payment_reservation (
                                                     id                      BIGSERIAL       NOT NULL PRIMARY KEY,
                                                     payment_id              UUID            NOT NULL REFERENCES p_payment(id) ON DELETE CASCADE,
    reservation_id          VARCHAR(255)    NOT NULL,
    price                   BIGINT,
    status                  VARCHAR(20)
    );

CREATE INDEX IF NOT EXISTS idx_payment_reservation_payment_id ON p_payment_reservation(payment_id);
CREATE INDEX IF NOT EXISTS idx_payment_reservation_reservation_id ON p_payment_reservation(reservation_id);
CREATE INDEX IF NOT EXISTS idx_payment_reservation_status ON p_payment_reservation(status);

COMMENT ON TABLE p_payment_reservation IS '결제-예매 연결 정보';

-- =============================================================================
-- 9. Ticket Service Schema
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS ticket_service;
SET search_path TO ticket_service, public;

CREATE TABLE IF NOT EXISTS p_ticket (
                                        id                      UUID            NOT NULL PRIMARY KEY,
                                        reservation_id          UUID            NOT NULL,
                                        product_id              BIGINT          NOT NULL,
                                        seat_id                 BIGINT          NOT NULL,
                                        seat_number             VARCHAR(20)     NOT NULL,
    grade                   VARCHAR(20)     NOT NULL,
    price                   BIGINT          NOT NULL,
    receive_method          VARCHAR(20)     NOT NULL,
    status                  VARCHAR(20)     NOT NULL,
    issued_at               TIMESTAMP,
    used_at                 TIMESTAMP,
    created_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by              VARCHAR(100)    NOT NULL,
    updated_at              TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by              VARCHAR(100)    NOT NULL,
    canceled_at             TIMESTAMP,
    deleted_at              TIMESTAMP,
    deleted_by              VARCHAR(100)
    );

CREATE INDEX IF NOT EXISTS idx_ticket_reservation_id ON p_ticket(reservation_id);
CREATE INDEX IF NOT EXISTS idx_ticket_product_id ON p_ticket(product_id);
CREATE INDEX IF NOT EXISTS idx_ticket_status ON p_ticket(status);
CREATE INDEX IF NOT EXISTS idx_ticket_deleted_at ON p_ticket(deleted_at);

COMMENT ON TABLE p_ticket IS '티켓 테이블';

-- =============================================================================
-- 10. Notification Service Schema
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS notification_service;
SET search_path TO notification_service, public;

CREATE TABLE IF NOT EXISTS p_notification (
                                              id                      BIGINT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
                                              created_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    channel                 VARCHAR(255)    NOT NULL,
    content                 TEXT,
    error_message           TEXT,
    event_type              VARCHAR(100)    NOT NULL,
    option                  TEXT,
    recipient               TEXT,
    retry_count             INTEGER         DEFAULT 0,
    sent_at                 TIMESTAMP(6),
    status                  VARCHAR(255)    NOT NULL,
    subject                 VARCHAR(500),
    template_code           VARCHAR(255)    NOT NULL,
    user_id                 UUID            NOT NULL,
    CONSTRAINT chk_notification_channel CHECK (channel IN ('EMAIL', 'SMS', 'MMS', 'SLACK')),
    CONSTRAINT chk_notification_status CHECK (status IN ('PENDING', 'PROCESSING', 'SENT', 'FAILED'))
    );

CREATE INDEX IF NOT EXISTS idx_notification_user_id ON p_notification(user_id);
CREATE INDEX IF NOT EXISTS idx_notification_status ON p_notification(status);
CREATE INDEX IF NOT EXISTS idx_notification_channel ON p_notification(channel);
CREATE INDEX IF NOT EXISTS idx_notification_event_type ON p_notification(event_type);
CREATE INDEX IF NOT EXISTS idx_notification_created_at ON p_notification(created_at);

COMMENT ON TABLE p_notification IS '알림 테이블';

CREATE TABLE IF NOT EXISTS p_email_send_history (
                                                    id                      BIGINT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
                                                    created_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    content                 TEXT            NOT NULL,
    email_address           VARCHAR(255)    NOT NULL,
    error_message           TEXT,
    is_html                 BOOLEAN         NOT NULL DEFAULT FALSE,
    notification_id         BIGINT          NOT NULL,
    sent_at                 TIMESTAMP(6),
    status                  VARCHAR(255)    NOT NULL,
    subject                 VARCHAR(500)    NOT NULL,
    CONSTRAINT chk_email_history_status CHECK (status IN ('PENDING', 'SUCCESS', 'FAILED'))
    );

CREATE INDEX IF NOT EXISTS idx_email_history_notification_id ON p_email_send_history(notification_id);
CREATE INDEX IF NOT EXISTS idx_email_history_status ON p_email_send_history(status);
CREATE INDEX IF NOT EXISTS idx_email_history_email_address ON p_email_send_history(email_address);
CREATE INDEX IF NOT EXISTS idx_email_history_created_at ON p_email_send_history(created_at);

COMMENT ON TABLE p_email_send_history IS '이메일 발송 이력 테이블';

CREATE TABLE IF NOT EXISTS p_mobile_send_history (
                                                     id                      BIGINT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
                                                     created_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    content                 TEXT            NOT NULL,
    error_message           TEXT,
    notification_id         BIGINT          NOT NULL,
    phone_number            VARCHAR(20)     NOT NULL,
    sender_response         TEXT,
    sent_at                 TIMESTAMP(6),
    status                  VARCHAR(255)    NOT NULL,
    CONSTRAINT chk_mobile_history_status CHECK (status IN ('PENDING', 'SUCCESS', 'FAILED'))
    );

CREATE INDEX IF NOT EXISTS idx_mobile_history_notification_id ON p_mobile_send_history(notification_id);
CREATE INDEX IF NOT EXISTS idx_mobile_history_status ON p_mobile_send_history(status);
CREATE INDEX IF NOT EXISTS idx_mobile_history_phone_number ON p_mobile_send_history(phone_number);
CREATE INDEX IF NOT EXISTS idx_mobile_history_created_at ON p_mobile_send_history(created_at);

COMMENT ON TABLE p_mobile_send_history IS '모바일(SMS/MMS) 발송 이력 테이블';

CREATE TABLE IF NOT EXISTS p_slack_send_history (
                                                    id                      BIGINT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
                                                    created_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP(6)    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    channel_id              VARCHAR(255),
    error_message           TEXT,
    message                 TEXT            NOT NULL,
    message_type            VARCHAR(255)    NOT NULL,
    notification_id         BIGINT          NOT NULL,
    sent_at                 TIMESTAMP(6),
    slack_user_id           VARCHAR(255),
    status                  VARCHAR(255)    NOT NULL,
    CONSTRAINT chk_slack_history_message_type CHECK (message_type IN ('DM', 'CHANNEL')),
    CONSTRAINT chk_slack_history_status CHECK (status IN ('PENDING', 'SUCCESS', 'FAILED'))
    );

CREATE INDEX IF NOT EXISTS idx_slack_history_notification_id ON p_slack_send_history(notification_id);
CREATE INDEX IF NOT EXISTS idx_slack_history_status ON p_slack_send_history(status);
CREATE INDEX IF NOT EXISTS idx_slack_history_message_type ON p_slack_send_history(message_type);
CREATE INDEX IF NOT EXISTS idx_slack_history_created_at ON p_slack_send_history(created_at);

COMMENT ON TABLE p_slack_send_history IS 'Slack 발송 이력 테이블';

-- =============================================================================
-- 11. Log Service Schema
-- =============================================================================
CREATE SCHEMA IF NOT EXISTS log_service;
SET search_path TO log_service, public;

CREATE TABLE IF NOT EXISTS p_reservation_seat_log (
                                                      id                      UUID            PRIMARY KEY,
                                                      reservation_seat_id     BIGINT          NOT NULL,
                                                      seat_number             VARCHAR(255)    NOT NULL,
    action_type             VARCHAR(50)     NOT NULL,
    actor_type              VARCHAR(20)     NOT NULL,
    actor_user_id           UUID,
    occurred_at             TIMESTAMP       NOT NULL
    );

CREATE INDEX IF NOT EXISTS idx_reservation_seat_log_seat_id ON p_reservation_seat_log(reservation_seat_id);
CREATE INDEX IF NOT EXISTS idx_reservation_seat_log_action_type ON p_reservation_seat_log(action_type);
CREATE INDEX IF NOT EXISTS idx_reservation_seat_log_occurred_at ON p_reservation_seat_log(occurred_at);

COMMENT ON TABLE p_reservation_seat_log IS '예매 좌석 로그 테이블';

CREATE TABLE IF NOT EXISTS p_arthall_domain_log (
                                                    id                      UUID            PRIMARY KEY,
                                                    domain_type             VARCHAR(20)     NOT NULL,
    domain_id               BIGINT          NOT NULL,
    action_type             VARCHAR(50)     NOT NULL,
    actor_type              VARCHAR(20)     NOT NULL,
    actor_user_id           UUID,
    occurred_at             TIMESTAMP       NOT NULL
    );

CREATE INDEX IF NOT EXISTS idx_arthall_domain_log_domain ON p_arthall_domain_log(domain_type, domain_id);
CREATE INDEX IF NOT EXISTS idx_arthall_domain_log_action_type ON p_arthall_domain_log(action_type);
CREATE INDEX IF NOT EXISTS idx_arthall_domain_log_occurred_at ON p_arthall_domain_log(occurred_at);

COMMENT ON TABLE p_arthall_domain_log IS '공연장/무대 도메인 로그 테이블';
COMMENT ON COLUMN p_arthall_domain_log.domain_type IS 'ARTHALL | STAGE';
COMMENT ON COLUMN p_arthall_domain_log.action_type IS 'ACTIVATED | INACTIVATED | DELETED';

CREATE TABLE IF NOT EXISTS p_product_log (
                                             id                      UUID            NOT NULL PRIMARY KEY,
                                             product_id              BIGINT          NOT NULL,
                                             action_type             VARCHAR(50)     NOT NULL,
    actor_type              VARCHAR(20)     NOT NULL,
    actor_user_id           UUID,
    occurred_at             TIMESTAMP       NOT NULL
    );

CREATE INDEX IF NOT EXISTS idx_product_log_product_id ON p_product_log(product_id);
CREATE INDEX IF NOT EXISTS idx_product_log_action_type ON p_product_log(action_type);
CREATE INDEX IF NOT EXISTS idx_product_log_occurred_at ON p_product_log(occurred_at);

COMMENT ON TABLE p_product_log IS '상품 로그 테이블';
COMMENT ON COLUMN p_product_log.action_type IS 'CREATED, UPDATED, SUBMITTED_FOR_APPROVAL, APPROVED, REJECTED, RESUBMITTED, SALE_SCHEDULED, SALE_STARTED, SALE_CLOSED, COMPLETED, CANCELLED 등';

CREATE TABLE IF NOT EXISTS p_reservation_log (
                                                 id                      UUID            NOT NULL PRIMARY KEY,
                                                 reservation_id          UUID            NOT NULL,
                                                 reservation_number      VARCHAR(255)    NOT NULL,
    action_type             VARCHAR(50)     NOT NULL,
    actor_type              VARCHAR(20)     NOT NULL,
    actor_user_id           UUID,
    occurred_at             TIMESTAMP       NOT NULL
    );

CREATE INDEX IF NOT EXISTS idx_reservation_log_reservation_id ON p_reservation_log(reservation_id);
CREATE INDEX IF NOT EXISTS idx_reservation_log_action_type ON p_reservation_log(action_type);
CREATE INDEX IF NOT EXISTS idx_reservation_log_occurred_at ON p_reservation_log(occurred_at);

COMMENT ON TABLE p_reservation_log IS '예매 로그 테이블';

CREATE TABLE IF NOT EXISTS p_ticket_log (
                                            id                      UUID            NOT NULL PRIMARY KEY,
                                            ticket_id               UUID            NOT NULL,
                                            receive_method          VARCHAR(255),
    action_type             VARCHAR(50)     NOT NULL,
    actor_type              VARCHAR(20)     NOT NULL,
    actor_user_id           UUID,
    occurred_at             TIMESTAMP       NOT NULL
    );

CREATE INDEX IF NOT EXISTS idx_ticket_log_ticket_id ON p_ticket_log(ticket_id);
CREATE INDEX IF NOT EXISTS idx_ticket_log_action_type ON p_ticket_log(action_type);
CREATE INDEX IF NOT EXISTS idx_ticket_log_occurred_at ON p_ticket_log(occurred_at);

COMMENT ON TABLE p_ticket_log IS '티켓 로그 테이블';

CREATE TABLE IF NOT EXISTS p_payment_log (
                                             id                      UUID            NOT NULL PRIMARY KEY,
                                             payment_id              UUID            NOT NULL,
                                             method                  VARCHAR(255),
    retry_count             INT             NOT NULL DEFAULT 0,
    action_type             VARCHAR(50)     NOT NULL,
    actor_type              VARCHAR(20)     NOT NULL,
    actor_user_id           UUID,
    occurred_at             TIMESTAMP       NOT NULL
    );

CREATE INDEX IF NOT EXISTS idx_payment_log_payment_id ON p_payment_log(payment_id);
CREATE INDEX IF NOT EXISTS idx_payment_log_action_type ON p_payment_log(action_type);
CREATE INDEX IF NOT EXISTS idx_payment_log_occurred_at ON p_payment_log(occurred_at);

COMMENT ON TABLE p_payment_log IS '결제 로그 테이블';

CREATE TABLE IF NOT EXISTS p_user_log (
                                          id                      UUID            NOT NULL PRIMARY KEY,
                                          user_id                 UUID            NOT NULL,
                                          action_type             VARCHAR(50)     NOT NULL,
    actor_type              VARCHAR(20)     NOT NULL,
    actor_user_id           UUID,
    occurred_at             TIMESTAMP       NOT NULL
    );

CREATE INDEX IF NOT EXISTS idx_user_log_user_id ON p_user_log(user_id);
CREATE INDEX IF NOT EXISTS idx_user_log_action_type ON p_user_log(action_type);
CREATE INDEX IF NOT EXISTS idx_user_log_occurred_at ON p_user_log(occurred_at);

COMMENT ON TABLE p_user_log IS '사용자 로그 테이블';

CREATE TABLE IF NOT EXISTS p_auth_log (
                                          id                      UUID            NOT NULL PRIMARY KEY,
                                          action_type             VARCHAR(50)     NOT NULL,
    actor_type              VARCHAR(20)     NOT NULL,
    actor_user_id           UUID            NOT NULL,
    occurred_at             TIMESTAMP       NOT NULL
    );

CREATE INDEX IF NOT EXISTS idx_auth_log_actor_user_id ON p_auth_log(actor_user_id);
CREATE INDEX IF NOT EXISTS idx_auth_log_action_type ON p_auth_log(action_type);
CREATE INDEX IF NOT EXISTS idx_auth_log_occurred_at ON p_auth_log(occurred_at);

COMMENT ON TABLE p_auth_log IS '인증 로그 테이블';
COMMENT ON COLUMN p_auth_log.actor_user_id IS 'auth_id';

-- =============================================================================
-- Reset search_path
-- =============================================================================
SET search_path TO public;

-- =============================================================================
-- 완료
-- =============================================================================
DO $$
BEGIN
    RAISE NOTICE 'Tickatch Database Initialization Complete!';
    RAISE NOTICE 'Schemas created: auth_service, user_service, file_service, product_service, reservation_seat, arthall_service, reservation_service, payment_service, ticket_service, notification_service, log_service';
    RAISE NOTICE 'Extensions enabled: vector (pgvector)';
END $$;