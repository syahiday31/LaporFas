<!doctype html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Atur Ulang Password — LaporFas</title>
    <style>
        body { margin: 0; padding: 24px; background: #f4f7fd; color: #303847; font: 16px Arial, sans-serif; }
        main { box-sizing: border-box; max-width: 440px; margin: 8vh auto; padding: 28px; background: white; border-radius: 16px; box-shadow: 0 8px 30px #19345c18; }
        h1 { margin-top: 0; color: #194b8f; font-size: 25px; }
        label { display: block; margin: 18px 0 7px; font-weight: 600; }
        input { box-sizing: border-box; width: 100%; padding: 12px; border: 1px solid #bdc9dc; border-radius: 8px; font: inherit; }
        button { width: 100%; margin-top: 22px; padding: 13px; border: 0; border-radius: 24px; background: #286bce; color: white; font: inherit; font-weight: 700; }
        #message { min-height: 24px; margin-top: 16px; line-height: 1.4; }
    </style>
</head>
<body>
<main>
    <h1>Atur Ulang Password</h1>
    <p>Buat password baru untuk akun LaporFas kamu.</p>
    <form id="reset-form">
        <input type="hidden" name="token" value="{{ $token }}">
        <input type="hidden" name="email" value="{{ $email }}">
        <label for="password">Password baru</label>
        <input id="password" name="password" type="password" minlength="8" autocomplete="new-password" required>
        <label for="password_confirmation">Ulangi password baru</label>
        <input id="password_confirmation" name="password_confirmation" type="password" minlength="8" autocomplete="new-password" required>
        <button type="submit">Simpan Password</button>
    </form>
    <p id="message" role="status" aria-live="polite"></p>
</main>
<script>
    const form = document.querySelector('#reset-form');
    const message = document.querySelector('#message');

    form.addEventListener('submit', async (event) => {
        event.preventDefault();
        message.textContent = 'Menyimpan password…';

        try {
            const response = await fetch(@json(url('/api/reset-password')), {
                method: 'POST',
                headers: { 'Accept': 'application/json', 'Content-Type': 'application/json' },
                body: JSON.stringify(Object.fromEntries(new FormData(form))),
            });
            const result = await response.json();

            if (!response.ok) throw new Error(result.message || 'Tautan reset tidak valid atau sudah kedaluwarsa.');

            form.hidden = true;
            message.textContent = 'Password berhasil diperbarui. Silakan masuk kembali di aplikasi LaporFas.';
        } catch (error) {
            message.textContent = error.message || 'Tidak dapat menghubungi server. Coba lagi.';
        }
    });
</script>
</body>
</html>
