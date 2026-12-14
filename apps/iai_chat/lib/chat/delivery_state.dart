/// Où en est un message. Le routeur remplira cet état ; les écrans l'affichent.
enum DeliveryState { pending, direct, relay, internet, failed }
