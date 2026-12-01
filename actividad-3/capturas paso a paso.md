primeros encendemos laragon o XAAMP estos son los gestores de bases de datos utilizados en la clase y inivializamos todo (aunque solo es necesario por el momento mysql.
![alt text](image.png)

luego habrimos la terminal desde laragon:
![alt text](image-1.png)

vamos a entrar directo a nuestro repositorio con el siguiente comando: 
cd "C:\Users\USUARIO\Downloads\TALLER-OPERACI-N-MAREA-ALTA-GRUPO-LUYGY-DANIEL-DANIEL-BOLA-OS\actividad-3"
![alt text](image-2.png)

en esta ocacion vamos a abrir el usuari root para no tener inconvenientes de permisos "solo lo hacemos en este espacio de pruebas" ya en lo laboral no en recomendable: 
mysql -u root --default-character-set=utf8mb4 --table

![alt text](image-3.png)

listo, cuando ya la consola nos enseñe que estamos dentro de la bases de datos vamos a ejecutar el script que nos suministro el documento en github: https://github.com/ProfeLucio/BD-2026-2/tree/main/actividad-3

hay que tenr en cuenta que este archivo script debemos de haberlo clonado o bajado del github y haberlo añadido a nuestra capeta para que asi cuando lo corramos se ejecute todo el contenido. 
el script de manera no tecnica lo que hace es ejecutar usa serie de instruciones ya diseñadas, nos ahorra tiempo el tener que ejecutar de manera redundante un mismo codigo, en este caso una bases de datos la cual ya esta comprobada.

El SOURCE Indica a MySQL que debe leer y ejecutar un archivo SQL.

![alt text](image-4.png)