const buttons_podpiska = document.getElementsByClassName('user_podpiska');

        for (let button of buttons_podpiska) {
            // console.log(button.value);
            button.addEventListener('click', (event) => {
                const select = {id: button.value };
                const data = Object.assign({}, select);
                //const data = button.value;
                event.preventDefault(); // Предотвращаем стандартную отправку формы
                
                fetch('/user_podpiska', { 
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' }, 
                    body: JSON.stringify(data)})
                    .then(response => response)
                    .then(data => console.log('Мы подписались на пользователя с id :', data))
                    .catch(error => console.error('Ошибка:', error));   
            });
        };