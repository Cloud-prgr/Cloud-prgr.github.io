
self.addEventListener("notificationclick", function (event) {

    event.notification.close();

    const chatUrl = new URL(
        "/firebase.html",
        self.location.origin
    ).href;

    event.waitUntil(

        clients.matchAll({
            type: "window",
            includeUncontrolled: true
        }).then(async function (clientList) {

            // Если чат уже открыт, переключаемся на него
            for (const client of clientList) {

                if ("focus" in client) {

                    if (client.url === chatUrl) {
                        return client.focus();
                    }

                    // Если открыта другая страница сайта,
                    // переходим на страницу чата
                    if ("navigate" in client) {

                        await client.navigate(chatUrl);

                        return client.focus();

                    }

                }

            }

            // Если сайт не открыт, открываем чат
            return clients.openWindow(chatUrl);

        })

    );

});
