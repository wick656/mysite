from django.test import TestCase
from django.urls import reverse


class IndexViewTest(TestCase):
    def test_index_returns_required_text(self):
        response = self.client.get("/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.content.decode("utf-8"), "Python 开发部署实训作业")
