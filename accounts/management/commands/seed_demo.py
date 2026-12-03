"""Create the deployment demo accounts, products, and sample orders.

The command is idempotent so it can run safely on every deployment. It exists
so the hosted site always has one working account per role plus enough sample
data to demonstrate the core feature.
"""

from decimal import Decimal

from django.core.management.base import BaseCommand
from django.db import transaction

from accounts.models import User
from products.management.commands.seed_products import SAMPLE_PRODUCTS
from products.models import Order, Product

DEMO_ACCOUNTS = [
    {
        'username': 'admin.test',
        'password': 'EzyTechAdmin2026!',
        'role': 'admin',
        'first_name': 'EzyTech',
        'last_name': 'Admin',
        'email': 'admin.test@ezytech.example',
        'is_staff': True,
    },
    {
        'username': 'customer.test',
        'password': 'EzyTechCustomer2026!',
        'role': 'customer',
        'first_name': 'EzyTech',
        'last_name': 'Customer',
        'email': 'customer.test@ezytech.example',
        'is_staff': False,
    },
]


class Command(BaseCommand):
    help = 'Create demo accounts, sample products, and sample orders for the deployment.'

    @transaction.atomic
    def handle(self, *args, **options):
        accounts = {}
        for data in DEMO_ACCOUNTS:
            password = data['password']
            defaults = {
                key: value
                for key, value in data.items()
                if key not in {'username', 'password'}
            }
            user, created = User.objects.update_or_create(
                username=data['username'],
                defaults=defaults,
            )
            user.set_password(password)
            user.save(update_fields=['password'])
            accounts[data['role']] = user
            self.stdout.write(
                f'{"Created" if created else "Updated"} {data["role"]} account: '
                f'{user.username}'
            )

        admin = accounts['admin']
        products = []
        for data in SAMPLE_PRODUCTS:
            product, _ = Product.objects.update_or_create(
                name=data['name'],
                defaults={
                    'description': data['description'],
                    'price': data['price'],
                    'stock': data['stock'],
                    'created_by': admin,
                },
            )
            products.append(product)
        self.stdout.write(f'Sample products ready: {len(products)}.')

        customer = accounts['customer']
        if not Order.objects.filter(user=customer).exists():
            demo_orders = [
                (products[0], 1, Order.STATUS_PENDING),
                (products[1], 2, Order.STATUS_CONFIRMED),
                (products[2], 1, Order.STATUS_COMPLETED),
            ]
            for product, quantity, status in demo_orders:
                Order.objects.create(
                    user=customer,
                    product=product,
                    quantity=quantity,
                    total_price=product.price * quantity,
                    status=status,
                )
            self.stdout.write(f'Sample orders created: {len(demo_orders)}.')
        else:
            self.stdout.write('Customer already has orders; sample orders skipped.')

        self.stdout.write(self.style.SUCCESS('Demo data is ready.'))
