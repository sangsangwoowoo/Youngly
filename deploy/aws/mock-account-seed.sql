-- One-time demo fixture for the Youngly test account.
-- These are fictional KB accounts; this does not connect to a real bank.

START TRANSACTION;

INSERT IGNORE INTO interests (
    interest_id,
    interest_name,
    is_investment
) VALUES
    (1, 'IT/테크', TRUE),
    (2, '금융', TRUE),
    (3, '헬스케어/바이오', TRUE),
    (4, '에너지/친환경', TRUE),
    (5, '소비재/유통', TRUE),
    (6, '부동산/리츠', TRUE),
    (7, '자동차/모빌리티', TRUE),
    (8, '엔터테인먼트/미디어', TRUE),
    (9, '반도체', TRUE),
    (10, '해당 없음', TRUE),
    (11, '여행', FALSE),
    (12, '운동/피트니스', FALSE),
    (13, '게임', FALSE),
    (14, '독서', FALSE),
    (15, '반려동물', FALSE),
    (16, '요리/맛집', FALSE),
    (17, '뷰티/패션', FALSE),
    (18, '자기계발', FALSE),
    (19, '음악/공연', FALSE),
    (20, '재테크/경제', FALSE);

INSERT INTO kb_accounts (
    kb_account_id,
    account_type,
    account_number,
    bank_name,
    balance,
    interest_rate,
    name,
    birthday
)
SELECT
    'kb-demo-aws-deposit-01',
    'DEPOSIT',
    '025202-00-009101',
    '국민',
    2500000.00,
    0.10,
    '윤도현',
    '2001-04-15'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1
    FROM kb_accounts
    WHERE kb_account_id = 'kb-demo-aws-deposit-01'
);

INSERT INTO kb_accounts (
    kb_account_id,
    account_type,
    account_number,
    bank_name,
    balance,
    interest_rate,
    name,
    birthday
)
SELECT
    'kb-demo-aws-pension-01',
    'PENSION',
    '025202-11-229101',
    '국민',
    3800000.00,
    2.50,
    '윤도현',
    '2001-04-15'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1
    FROM kb_accounts
    WHERE kb_account_id = 'kb-demo-aws-pension-01'
);

UPDATE users
SET name = '윤도현',
    birthday = '2001-04-15'
WHERE login_id = 'younglytest06c1bb90';

SELECT ROW_COUNT() AS test_account_profile_rows_updated;

SELECT kb_account_id, account_type, name, birthday
FROM kb_accounts
WHERE kb_account_id IN (
    'kb-demo-aws-deposit-01',
    'kb-demo-aws-pension-01'
);

COMMIT;
