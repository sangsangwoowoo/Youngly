-- One-time demo fixture for the Youngly test account.
-- These are fictional KB accounts; this does not connect to a real bank.

START TRANSACTION;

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
